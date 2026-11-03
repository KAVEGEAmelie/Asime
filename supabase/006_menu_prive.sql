-- Asime — 006 : menu public sans liste des boutiques, et anciens liens qui redirigent.
-- À coller dans Supabase > SQL Editor > New query, puis Run (après 005).
--
-- Avant : n'importe qui pouvait lire toutes les boutiques (et leurs numéros WhatsApp)
-- avec la clé publique. Maintenant, le menu se lit seulement boutique par boutique,
-- avec son lien exact, par des fonctions.

begin;

-- ---------- Anciens liens (changement de nom de la boutique) ----------
-- L'ancien lien reste réservé 90 jours et mène à la boutique sous son nouveau lien.
create table if not exists anciens_liens (
  slug          text primary key,
  boutique_id   uuid not null references boutiques(id) on delete cascade,
  remplace_le   timestamptz not null default now()
);
alter table anciens_liens enable row level security;  -- aucune règle : lue seulement par les fonctions

create or replace function garder_ancien_lien() returns trigger
language plpgsql security definer set search_path = public as $$
begin
  if new.slug is distinct from old.slug then
    insert into anciens_liens (slug, boutique_id) values (old.slug, old.id)
      on conflict (slug) do update set boutique_id = excluded.boutique_id, remplace_le = now();
    -- La boutique reprend un de ses anciens liens : il redevient le lien actuel.
    delete from anciens_liens where slug = new.slug and boutique_id = new.id;
  end if;
  return new;
end $$;
drop trigger if exists t_boutiques_ancien_lien on boutiques;
create trigger t_boutiques_ancien_lien after update of slug on boutiques
  for each row execute function garder_ancien_lien();

-- Un ancien lien d'une autre boutique ne peut pas être repris pendant 90 jours.
create or replace function lien_pas_reserve() returns trigger
language plpgsql security definer set search_path = public as $$
begin
  if exists (select 1 from anciens_liens
             where slug = new.slug and boutique_id <> new.id and remplace_le > now() - interval '90 days') then
    raise exception 'duplicate key value violates unique constraint "boutiques_slug_key" (lien réservé)'
      using errcode = '23505';
  end if;
  return new;
end $$;
drop trigger if exists t_boutiques_lien_reserve on boutiques;
create trigger t_boutiques_lien_reserve before insert or update of slug on boutiques
  for each row execute function lien_pas_reserve();

-- ---------- Lecture du menu, boutique par boutique ----------
-- Boutique du lien (actuel ou ancien). Si « slug » diffère du lien demandé,
-- le menu public redirige vers le nouveau lien.
create or replace function menu_boutique(p_slug text) returns setof menu_boutiques
language sql stable security definer set search_path = public as $$
  select * from menu_boutiques
  where slug = coalesce(
    (select slug from boutiques where slug = p_slug),
    (select b.slug from anciens_liens a join boutiques b on b.id = a.boutique_id where a.slug = p_slug));
$$;

create or replace function menu_produits_de(p_slug text) returns setof menu_produits
language sql stable security definer set search_path = public as $$
  select * from menu_produits where slug = p_slug order by position;
$$;

-- Le lien est-il libre ? (création de boutique et changement de lien dans l'appli)
create or replace function lien_disponible(p_slug text) returns boolean
language sql stable security definer set search_path = public as $$
  select not exists (select 1 from boutiques
                     where slug = p_slug and owner_id is distinct from auth.uid())
     and not exists (select 1 from anciens_liens a join boutiques b on b.id = a.boutique_id
                     where a.slug = p_slug and b.owner_id is distinct from auth.uid()
                       and a.remplace_le > now() - interval '90 days');
$$;

-- Les vues ne sont plus lisibles directement : plus de liste complète des boutiques.
revoke select on menu_boutiques, menu_produits from anon, authenticated;
revoke all on function menu_boutique(text), menu_produits_de(text), lien_disponible(text) from public;
grant execute on function menu_boutique(text), menu_produits_de(text), lien_disponible(text) to anon, authenticated;

commit;
