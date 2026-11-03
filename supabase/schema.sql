-- =====================================================================
-- Asime — schéma de base de données (Supabase / PostgreSQL)
-- Montants en FCFA, stockés en entiers (pas de décimales).
-- À coller dans Supabase > SQL Editor, puis "Run".
-- Ensuite exécuter 002_conformite_cahier.sql de la même façon.
-- =====================================================================

-- ---------- Types ----------
create type statut_commande as enum ('en_attente', 'prete', 'livree', 'annulee');
create type mode_remise     as enum ('livraison', 'retrait', 'sur_place');
create type moyen_paiement  as enum ('cash', 'mixx', 'moov', 'virement', 'credit');

-- ---------- Mise à jour automatique de updated_at (sert à la synchro hors ligne) ----------
create or replace function set_updated_at() returns trigger
language plpgsql as $$
begin
  new.updated_at = now();
  return new;
end $$;

-- ---------- Boutiques (une par vendeuse) ----------
create table boutiques (
  id          uuid primary key default gen_random_uuid(),
  owner_id    uuid not null references auth.users(id) on delete cascade,
  nom         text not null check (char_length(nom) between 2 and 60),
  slug        text not null unique check (slug ~ '^[a-z0-9-]{3,40}$'), -- asime.tg/<slug>
  whatsapp    text not null,             -- numéro où la boutique reçoit les commandes
  ville       text,
  zones       text,                      -- ex. "Bè, Tokoin"
  horaires    text,                      -- ex. "Ouvert jusqu'à 20h"
  created_at  timestamptz not null default now(),
  updated_at  timestamptz not null default now()
);
create index on boutiques (owner_id);

-- ---------- Produits ----------
create table produits (
  id           uuid primary key default gen_random_uuid(),
  boutique_id  uuid not null references boutiques(id) on delete cascade,
  nom          text not null check (char_length(nom) between 1 and 60),
  description  text check (char_length(description) <= 140),
  prix         integer not null check (prix >= 0),
  categorie    text,
  photo_path   text,                     -- chemin dans le stockage Supabase
  disponible   boolean not null default true,
  position     integer not null default 0,
  supprime     boolean not null default false,  -- suppression "douce" pour la synchro
  created_at   timestamptz not null default now(),
  updated_at   timestamptz not null default now()
);
create index on produits (boutique_id, position);
create index on produits (boutique_id, updated_at);

-- ---------- Clientes ----------
create table clientes (
  id           uuid primary key default gen_random_uuid(),
  boutique_id  uuid not null references boutiques(id) on delete cascade,
  nom          text not null check (char_length(nom) between 1 and 60),
  telephone    text,
  note         text check (char_length(note) <= 200),
  supprime     boolean not null default false,
  created_at   timestamptz not null default now(),
  updated_at   timestamptz not null default now()
);
create index on clientes (boutique_id, nom);
create index on clientes (boutique_id, updated_at);

-- ---------- Commandes ----------
create table commandes (
  id           uuid primary key default gen_random_uuid(),
  boutique_id  uuid not null references boutiques(id) on delete cascade,
  cliente_id   uuid references clientes(id) on delete set null,
  statut       statut_commande not null default 'en_attente',
  remise       mode_remise not null default 'retrait',
  adresse      text,
  total        integer not null default 0 check (total >= 0),
  supprime     boolean not null default false,
  created_at   timestamptz not null default now(),
  updated_at   timestamptz not null default now()
);
create index on commandes (boutique_id, created_at desc);
create index on commandes (boutique_id, statut);
create index on commandes (boutique_id, updated_at);
create index on commandes (cliente_id);

-- ---------- Lignes de commande ----------
create table lignes_commande (
  id             uuid primary key default gen_random_uuid(),
  commande_id    uuid not null references commandes(id) on delete cascade,
  produit_id     uuid references produits(id) on delete set null,
  nom_produit    text not null,           -- copié au moment de la vente (le nom peut changer ensuite)
  quantite       integer not null check (quantite > 0),
  prix_unitaire  integer not null check (prix_unitaire >= 0),
  updated_at     timestamptz not null default now()
);
create index on lignes_commande (commande_id);

-- ---------- Paiements ----------
create table paiements (
  id           uuid primary key default gen_random_uuid(),
  boutique_id  uuid not null references boutiques(id) on delete cascade,
  commande_id  uuid references commandes(id) on delete set null,
  cliente_id   uuid references clientes(id) on delete set null,
  montant      integer not null check (montant > 0),
  moyen        moyen_paiement not null,
  paye_le      timestamptz not null default now(),
  supprime     boolean not null default false,
  updated_at   timestamptz not null default now()
);
create index on paiements (boutique_id, paye_le desc);
create index on paiements (cliente_id);
create index on paiements (boutique_id, updated_at);

-- ---------- Triggers updated_at ----------
create trigger t_boutiques_upd before update on boutiques       for each row execute function set_updated_at();
create trigger t_produits_upd  before update on produits        for each row execute function set_updated_at();
create trigger t_clientes_upd  before update on clientes        for each row execute function set_updated_at();
create trigger t_commandes_upd before update on commandes       for each row execute function set_updated_at();
create trigger t_lignes_upd    before update on lignes_commande for each row execute function set_updated_at();
create trigger t_paiements_upd before update on paiements       for each row execute function set_updated_at();

-- =====================================================================
-- SÉCURITÉ : chaque vendeuse ne voit QUE ses propres données (RLS)
-- =====================================================================
alter table boutiques       enable row level security;
alter table produits        enable row level security;
alter table clientes        enable row level security;
alter table commandes       enable row level security;
alter table lignes_commande enable row level security;
alter table paiements       enable row level security;

-- La boutique appartient-elle à l'utilisatrice connectée ?
create or replace function est_ma_boutique(b uuid) returns boolean
language sql stable security definer set search_path = public as $$
  select exists (select 1 from boutiques where id = b and owner_id = auth.uid());
$$;

-- Boutiques : la propriétaire gère la sienne
create policy boutique_proprio on boutiques for all
  using (owner_id = auth.uid()) with check (owner_id = auth.uid());

-- Tables liées à une boutique
create policy produits_proprio  on produits  for all using (est_ma_boutique(boutique_id)) with check (est_ma_boutique(boutique_id));
create policy clientes_proprio  on clientes  for all using (est_ma_boutique(boutique_id)) with check (est_ma_boutique(boutique_id));
create policy commandes_proprio on commandes for all using (est_ma_boutique(boutique_id)) with check (est_ma_boutique(boutique_id));
create policy paiements_proprio on paiements for all using (est_ma_boutique(boutique_id)) with check (est_ma_boutique(boutique_id));
create policy lignes_proprio on lignes_commande for all
  using (exists (select 1 from commandes c where c.id = commande_id and est_ma_boutique(c.boutique_id)))
  with check (exists (select 1 from commandes c where c.id = commande_id and est_ma_boutique(c.boutique_id)));

-- =====================================================================
-- MENU PUBLIC (lecture seule, sans connexion)
-- On expose uniquement le catalogue via une vue : jamais les clientes,
-- les commandes ni les paiements.
-- =====================================================================
create or replace view menu_public with (security_invoker = false) as
  select b.slug, b.nom as boutique, b.whatsapp, b.ville, b.zones, b.horaires,
         p.id as produit_id, p.nom, p.description, p.prix, p.categorie,
         p.photo_path, p.disponible, p.position
  from boutiques b
  join produits p on p.boutique_id = b.id and p.supprime = false;

revoke all on menu_public from public;
grant select on menu_public to anon, authenticated;
