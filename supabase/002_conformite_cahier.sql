-- =====================================================================
-- Asime — migration 002 : mise en conformité avec le cahier des charges
-- À exécuter APRÈS schema.sql, dans Supabase > SQL Editor, puis "Run".
-- Tout passe ou rien ne passe (transaction).
-- =====================================================================
begin;

-- ---------- Types ----------
create type activite_boutique as enum (
  'nourriture', 'boissons', 'cosmetique', 'bijoux', 'mode', 'revente', 'savons_bien_etre', 'services'
);
create type paiement_prevu   as enum ('deja_paye', 'plus_tard', 'cash_livraison');
create type offre_abonnement as enum ('essai', 'gratuit', 'pro');

-- "credit" n'est pas un moyen de paiement : « Paiera plus tard » = aucun paiement.
-- Échoue volontairement si un paiement "credit" existe déjà.
alter type moyen_paiement rename to moyen_paiement_ancien;
create type moyen_paiement as enum ('cash', 'mixx', 'moov', 'virement');
alter table paiements alter column moyen type moyen_paiement using moyen::text::moyen_paiement;
drop type moyen_paiement_ancien;

-- ---------- Boutiques : profil, menu public, relances (sections 4.4, 10.1, 10.2) ----------
alter table boutiques
  add column prenom          text check (char_length(prenom) between 1 and 40),  -- « Bonjour, [prénom] »
  add column activite        activite_boutique,                                 -- « Ce que je vends »
  add column description     text check (char_length(description) <= 140),
  add column logo_path       text,
  add column numero_mixx     text,
  add column numero_moov     text,
  add column message_relance text check (char_length(message_relance) <= 500); -- null = message par défaut
alter table boutiques add constraint boutiques_owner_unique unique (owner_id); -- une boutique par vendeuse

-- ---------- Commandes (sections 6.3 et 11) ----------
alter table commandes
  add column numero          text check (numero ~ '^[A-HJ-NP-Z2-9]{4}$'), -- sans O, 0, I, 1
  add column note            text check (char_length(note) <= 200),
  add column frais_livraison integer not null default 0 check (frais_livraison >= 0),
  add column paiement_prevu  paiement_prevu not null default 'plus_tard'; -- distingue « Non payé » et « Cash à la livraison »
create unique index on commandes (boutique_id, numero);

-- ---------- Lignes de commande : boutique_id et suppression douce pour la synchro ----------
alter table lignes_commande
  add column boutique_id uuid references boutiques(id) on delete cascade,
  add column supprime    boolean not null default false,
  add column created_at  timestamptz not null default now();
update lignes_commande l set boutique_id = c.boutique_id from commandes c where c.id = l.commande_id;
alter table lignes_commande alter column boutique_id set not null;
create index on lignes_commande (boutique_id, updated_at);

drop policy lignes_proprio on lignes_commande;
create policy lignes_proprio on lignes_commande for all
  using (est_ma_boutique(boutique_id))
  with check (est_ma_boutique(boutique_id)
              and exists (select 1 from commandes c where c.id = commande_id and c.boutique_id = lignes_commande.boutique_id));

-- ---------- Paiements ----------
alter table paiements add column created_at timestamptz not null default now();

-- ---------- Total d'une commande : toujours calculé, jamais saisi (section 11) ----------
create or replace function somme_lignes(c uuid) returns integer
language sql stable as $$
  select coalesce(sum(quantite * prix_unitaire), 0)::integer
  from lignes_commande where commande_id = c and not supprime;
$$;

create or replace function calcul_total_commande() returns trigger
language plpgsql as $$
begin
  new.total = somme_lignes(new.id) + new.frais_livraison;
  return new;
end $$;
create trigger t_commandes_total before insert or update on commandes
  for each row execute function calcul_total_commande();

create or replace function lignes_maj_total() returns trigger
language plpgsql as $$
begin
  -- Le trigger t_commandes_total recalcule le total.
  update commandes set total = 0
  where id in (old.commande_id, new.commande_id);
  return null;
end $$;
create trigger t_lignes_total after insert or update or delete on lignes_commande
  for each row execute function lignes_maj_total();

update commandes set total = 0; -- recalcule les totaux existants

-- ---------- Abonnements (section 10.4) ----------
-- Écrits uniquement par le serveur (service_role) après vérification FedaPay.
create table abonnements (
  id                uuid primary key default gen_random_uuid(),
  boutique_id       uuid not null references boutiques(id) on delete cascade,
  offre             offre_abonnement not null,
  debut             timestamptz not null default now(),
  fin               timestamptz not null,
  montant           integer not null default 0 check (montant >= 0),
  reference_fedapay text unique,
  created_at        timestamptz not null default now(),
  check (fin > debut)
);
create index on abonnements (boutique_id, fin desc);
alter table abonnements enable row level security;
create policy abonnements_lecture on abonnements for select using (est_ma_boutique(boutique_id));

-- Offre en cours : sans abonnement actif, la boutique est en Gratuit.
create or replace function offre_actuelle(b uuid) returns offre_abonnement
language sql stable security definer set search_path = public as $$
  select coalesce(
    (select offre from abonnements where boutique_id = b and now() between debut and fin
     order by fin desc limit 1),
    'gratuit');
$$;

-- Essai gratuit de 30 jours à la création de la boutique.
create or replace function creer_essai() returns trigger
language plpgsql security definer set search_path = public as $$
begin
  insert into abonnements (boutique_id, offre, debut, fin) values (new.id, 'essai', now(), now() + interval '30 days');
  return new;
end $$;
create trigger t_boutiques_essai after insert on boutiques
  for each row execute function creer_essai();

insert into abonnements (boutique_id, offre, debut, fin)
  select id, 'essai', created_at, created_at + interval '30 days' from boutiques;

-- ---------- Relances (section 8.5) ----------
create table relances (
  id           uuid primary key default gen_random_uuid(),
  boutique_id  uuid not null references boutiques(id) on delete cascade,
  cliente_id   uuid not null references clientes(id) on delete cascade,
  envoyee_le   timestamptz not null default now(),
  supprime     boolean not null default false,
  created_at   timestamptz not null default now(),
  updated_at   timestamptz not null default now()
);
create index on relances (cliente_id, envoyee_le desc);
create index on relances (boutique_id, updated_at);
create trigger t_relances_upd before update on relances for each row execute function set_updated_at();
alter table relances enable row level security;
create policy relances_proprio on relances for all using (est_ma_boutique(boutique_id)) with check (est_ma_boutique(boutique_id));

-- ---------- Paniers envoyés depuis le menu public (section 9.3) ----------
-- Créés uniquement par la fonction envoyer_panier ; la vendeuse les lit et les importe.
create table paniers_menu (
  id           uuid primary key default gen_random_uuid(),
  boutique_id  uuid not null references boutiques(id) on delete cascade,
  numero       text not null check (numero ~ '^[A-HJ-NP-Z2-9]{4}$'),
  prenom       text not null check (char_length(prenom) between 1 and 40),
  remise       mode_remise not null check (remise in ('retrait', 'livraison')),
  adresse      text check (char_length(adresse) <= 200),
  note         text check (char_length(note) <= 200),
  articles     jsonb not null,           -- [{produit_id, nom, quantite, prix_unitaire}]
  total        integer not null check (total >= 0),
  commande_id  uuid references commandes(id) on delete set null, -- rempli à l'import
  created_at   timestamptz not null default now(),
  updated_at   timestamptz not null default now(),
  unique (boutique_id, numero)
);
create index on paniers_menu (boutique_id, updated_at);
create trigger t_paniers_upd before update on paniers_menu for each row execute function set_updated_at();
alter table paniers_menu enable row level security;
create policy paniers_lecture on paniers_menu for select using (est_ma_boutique(boutique_id));
create policy paniers_import  on paniers_menu for update using (est_ma_boutique(boutique_id)) with check (est_ma_boutique(boutique_id));

-- =====================================================================
-- MENU PUBLIC : deux vues (une boutique sans produit doit quand même exister)
-- =====================================================================
drop view menu_public;

create view menu_boutiques with (security_invoker = false) as
  select b.slug, b.nom, b.description, b.logo_path, b.whatsapp, b.ville, b.zones, b.horaires,
         o.offre = 'gratuit' as mention_appam,           -- « Fait avec Asime »
         (o.offre <> 'gratuit' or (
            select count(*) from commandes c
            where c.boutique_id = b.id and not c.supprime and c.statut <> 'annulee'
              and c.created_at >= date_trunc('month', now() at time zone 'Africa/Lome') at time zone 'Africa/Lome'
          ) < 30) as commandes_ouvertes
  from boutiques b
  cross join lateral (select offre_actuelle(b.id) as offre) o;

-- En Gratuit, seuls les 15 premiers produits (ordre du catalogue) sont visibles.
create view menu_produits with (security_invoker = false) as
  select b.slug, p.id as produit_id, p.nom, p.description, p.prix, p.categorie,
         p.photo_path, p.disponible, p.position
  from boutiques b
  cross join lateral (select offre_actuelle(b.id) as offre) o
  cross join lateral (
    select p.*, row_number() over (order by p.position, p.created_at) as rang
    from produits p where p.boutique_id = b.id and not p.supprime
  ) p
  where o.offre <> 'gratuit' or p.rang <= 15;

revoke all on menu_boutiques, menu_produits from public;
grant select on menu_boutiques, menu_produits to anon, authenticated;

-- Envoi d'un panier par la cliente. Les prix sont relus en base : on ne fait
-- jamais confiance au prix envoyé par le navigateur. Renvoie le numéro court.
create or replace function envoyer_panier(
  p_slug text, p_prenom text, p_remise mode_remise, p_adresse text, p_note text, p_articles jsonb
) returns text
language plpgsql security definer set search_path = public as $$
declare
  v_boutique uuid;
  v_articles jsonb := '[]';
  v_total    integer := 0;
  v_numero   text;
  v_quantite integer;
  a          jsonb;
  p          record;
begin
  select id into v_boutique from boutiques where slug = p_slug;
  if v_boutique is null then raise exception 'boutique_inconnue'; end if;
  if not (select commandes_ouvertes from menu_boutiques where slug = p_slug) then
    raise exception 'commandes_indisponibles';
  end if;
  if (select count(*) from paniers_menu where boutique_id = v_boutique and created_at > now() - interval '10 minutes') >= 50 then
    raise exception 'trop_de_paniers';
  end if;

  p_prenom := trim(p_prenom);
  if p_prenom is null or char_length(p_prenom) not between 1 and 40 then raise exception 'prenom_invalide'; end if;
  if p_remise not in ('retrait', 'livraison') then raise exception 'remise_invalide'; end if;
  if p_remise = 'livraison' and coalesce(trim(p_adresse), '') = '' then raise exception 'adresse_obligatoire'; end if;
  if jsonb_typeof(p_articles) is distinct from 'array' or jsonb_array_length(p_articles) not between 1 and 50 then
    raise exception 'panier_invalide';
  end if;

  for a in select * from jsonb_array_elements(p_articles) loop
    v_quantite := (a->>'quantite')::integer;
    if v_quantite is null or v_quantite not between 1 and 99 then raise exception 'quantite_invalide'; end if;
    select produit_id, nom, prix into p from menu_produits
      where slug = p_slug and produit_id = (a->>'produit_id')::uuid and disponible;
    if not found then raise exception 'produit_indisponible'; end if;
    v_articles := v_articles || jsonb_build_object(
      'produit_id', p.produit_id, 'nom', p.nom, 'quantite', v_quantite, 'prix_unitaire', p.prix);
    v_total := v_total + v_quantite * p.prix;
  end loop;

  loop
    select string_agg(substr('ABCDEFGHJKLMNPQRSTUVWXYZ23456789', 1 + floor(random() * 32)::integer, 1), '')
      into v_numero from generate_series(1, 4);
    exit when not exists (select 1 from paniers_menu where boutique_id = v_boutique and numero = v_numero)
          and not exists (select 1 from commandes    where boutique_id = v_boutique and numero = v_numero);
  end loop;

  insert into paniers_menu (boutique_id, numero, prenom, remise, adresse, note, articles, total)
  values (v_boutique, v_numero, p_prenom, p_remise, nullif(trim(p_adresse), ''), nullif(trim(p_note), ''), v_articles, v_total);
  return v_numero;
end $$;

revoke all on function envoyer_panier(text, text, mode_remise, text, text, jsonb) from public;
grant execute on function envoyer_panier(text, text, mode_remise, text, text, jsonb) to anon, authenticated;

commit;
