-- Asime — 007 : paiement de l'offre Pro avec FedaPay (cahier §10.4).
-- À coller dans Supabase > SQL Editor > New query, puis Run (après 006).
--
-- Le paiement est créé et vérifié par les fonctions serveur supabase/functions/ :
-- l'appli ne peut ni choisir le prix, ni activer Pro elle-même.

begin;

-- ---------- Tarifs (modifiables dans Table Editor > tarifs_pro) ----------
create table if not exists tarifs_pro (
  duree_mois  integer primary key check (duree_mois in (1, 3, 12)),
  montant     integer not null check (montant >= 100),   -- FCFA
  actif       boolean not null default true
);
alter table tarifs_pro enable row level security;
drop policy if exists tarifs_lecture on tarifs_pro;
create policy tarifs_lecture on tarifs_pro for select to authenticated using (actif);

-- Prix provisoires, À CONFIRMER avant de passer en mode réel.
insert into tarifs_pro (duree_mois, montant) values (1, 1500), (3, 4000), (12, 15000)
  on conflict (duree_mois) do nothing;

-- ---------- Paiements d'abonnement ----------
create table if not exists paiements_abonnement (
  id             uuid primary key default gen_random_uuid(),
  boutique_id    uuid not null references boutiques(id) on delete cascade,
  duree_mois     integer not null,
  montant        integer not null check (montant > 0),
  mode           text not null check (mode in ('sandbox', 'live')),
  fedapay_id     bigint unique,
  statut         text not null default 'en_attente'
                 check (statut in ('en_attente', 'approuve', 'refuse', 'annule')),
  abonnement_id  uuid references abonnements(id) on delete set null,
  created_at     timestamptz not null default now(),
  traite_le      timestamptz
);
create index if not exists paiements_abonnement_boutique on paiements_abonnement (boutique_id, created_at desc);
alter table paiements_abonnement enable row level security;
-- La vendeuse voit ses paiements (historique) ; seules les fonctions serveur écrivent.
drop policy if exists paiements_abonnement_lecture on paiements_abonnement;
create policy paiements_abonnement_lecture on paiements_abonnement for select to authenticated
  using (est_ma_boutique(boutique_id));

-- ---------- Activation, une seule fois par paiement ----------
-- Appelée par les fonctions serveur (clé service_role) après vérification chez FedaPay.
-- Pro commence maintenant, ou à la fin du Pro en cours (renouvellement anticipé).
create or replace function activer_pro(p_paiement uuid) returns timestamptz
language plpgsql security definer set search_path = public as $$
declare
  p      paiements_abonnement;
  debut  timestamptz;
  ab     uuid;
  fin    timestamptz;
begin
  select * into p from paiements_abonnement where id = p_paiement for update;
  if not found then raise exception 'paiement_inconnu'; end if;
  if p.statut = 'approuve' then
    return (select a.fin from abonnements a where a.id = p.abonnement_id);
  end if;

  select greatest(now(), coalesce(max(a.fin), now())) into debut
    from abonnements a
    where a.boutique_id = p.boutique_id and a.offre = 'pro' and a.fin > now();
  fin := debut + make_interval(months => p.duree_mois);

  insert into abonnements (boutique_id, offre, debut, fin, montant, reference_fedapay)
    values (p.boutique_id, 'pro', debut, fin, p.montant, p.mode || ':' || p.fedapay_id)
    returning id into ab;
  update paiements_abonnement set statut = 'approuve', abonnement_id = ab, traite_le = now()
    where id = p_paiement;
  return fin;
end $$;
revoke all on function activer_pro(uuid) from public, anon, authenticated;
grant execute on function activer_pro(uuid) to service_role;

commit;
