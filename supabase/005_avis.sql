-- Asime — 005 : avis des vendeuses (Profil > Aide > Donner mon avis).
-- À coller dans Supabase > SQL Editor > New query, puis Run (après 004).
-- Les avis se lisent dans Table Editor > avis.

begin;

create table if not exists avis (
  id               uuid primary key default gen_random_uuid(),
  boutique_id      uuid not null references boutiques(id) on delete cascade,
  sujet            text not null check (sujet in ('idee', 'probleme', 'jaime', 'autre')),
  note             smallint check (note between 1 and 5),
  message          text not null check (char_length(message) between 3 and 1000),
  recontacter      boolean not null default true,
  version_appli    text,
  appareil         text,
  traite           boolean not null default false,  -- à cocher dans Table Editor une fois lu
  created_at       timestamptz not null default now()
);
create index if not exists avis_recents on avis (created_at desc);

alter table avis enable row level security;

-- La vendeuse envoie ses avis et peut revoir les siens ; elle ne voit jamais ceux des autres.
drop policy if exists avis_envoi on avis;
drop policy if exists avis_lecture on avis;
create policy avis_envoi on avis for insert to authenticated with check (est_ma_boutique(boutique_id));
create policy avis_lecture on avis for select to authenticated using (est_ma_boutique(boutique_id));

-- Anti-abus : 10 avis par heure et par boutique.
create or replace function avis_limite() returns trigger
language plpgsql security definer set search_path = public as $$
begin
  if (select count(*) from avis where boutique_id = new.boutique_id and created_at > now() - interval '1 hour') >= 10 then
    raise exception 'trop_d_avis';
  end if;
  new.traite := false;
  return new;
end $$;
drop trigger if exists t_avis_limite on avis;
create trigger t_avis_limite before insert on avis for each row execute function avis_limite();

commit;
