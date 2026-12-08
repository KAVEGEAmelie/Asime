-- Asime — 009 : alerte « Nouvelle commande » sur le téléphone, même appli fermée.
-- À coller dans Supabase > SQL Editor > New query, puis Run (après 008).
--
-- 1. L'appli inscrit le jeton Firebase du téléphone (enregistrer_appareil).
-- 2. Une commande du menu ajoute une ligne dans paniers_menu (envoyer_panier, 008).
-- 3. Le déclencheur ci-dessous appelle la fonction notifier-commande, qui envoie l'alerte
--    à tous les téléphones de la boutique avec Firebase Cloud Messaging (gratuit).
--
-- La fonction n'a pas besoin de secret de notre part : elle relit le panier dans la base,
-- n'alerte que pour un panier réel de moins de 10 minutes, et une seule fois (notifie_le).

begin;

create extension if not exists pg_net with schema extensions;

-- ---------- Téléphones inscrits aux alertes ----------
create table if not exists appareils (
  jeton       text primary key,                 -- jeton Firebase du téléphone
  boutique_id uuid not null references boutiques(id) on delete cascade,
  plateforme  text not null default 'android' check (plateforme in ('android', 'ios')),
  created_at  timestamptz not null default now(),
  updated_at  timestamptz not null default now()
);
create index if not exists appareils_boutique on appareils (boutique_id);
-- Aucun accès direct depuis l'appli : seulement par les deux fonctions ci-dessous.
alter table appareils enable row level security;

-- Le même téléphone peut changer de compte : le jeton passe à la nouvelle boutique.
create or replace function enregistrer_appareil(p_jeton text, p_plateforme text default 'android')
returns void
language plpgsql security definer set search_path = public as $$
declare
  v_boutique uuid;
begin
  select id into v_boutique from boutiques where owner_id = auth.uid();
  if v_boutique is null then raise exception 'boutique_inconnue'; end if;
  if p_jeton is null or char_length(p_jeton) not between 20 and 4096 then raise exception 'jeton_invalide'; end if;
  insert into appareils (jeton, boutique_id, plateforme)
  values (p_jeton, v_boutique, coalesce(p_plateforme, 'android'))
  on conflict (jeton) do update
    set boutique_id = excluded.boutique_id, plateforme = excluded.plateforme, updated_at = now();
end $$;

create or replace function oublier_appareil(p_jeton text)
returns void
language sql security definer set search_path = public as $$
  delete from appareils where jeton = p_jeton and est_ma_boutique(boutique_id);
$$;

revoke all on function enregistrer_appareil(text, text) from public;
revoke all on function oublier_appareil(text) from public;
grant execute on function enregistrer_appareil(text, text) to authenticated;
grant execute on function oublier_appareil(text) to authenticated;

-- ---------- Alerte à chaque nouveau panier ----------
alter table paniers_menu add column if not exists notifie_le timestamptz;

create or replace function alerter_nouveau_panier() returns trigger
language plpgsql security definer set search_path = public, extensions as $$
begin
  -- Adresse et clé publique (publishable) du projet : les mêmes que dans l'appli et le menu.
  -- Supabase refuse tout appel de fonction sans clé, même avec « Verify JWT » désactivé.
  perform net.http_post(
    url := 'https://ambsrcbvkbqtqzuildsr.supabase.co/functions/v1/notifier-commande',
    body := jsonb_build_object('panier_id', new.id),
    headers := jsonb_build_object(
      'Content-Type', 'application/json',
      'apikey', 'sb_publishable_Ce4V0IE3RN4gUEdiugDmvA_MyDI0mv_'
    ),
    timeout_milliseconds := 5000
  );
  return new;
exception when others then
  -- Une alerte manquée ne doit jamais empêcher la commande : l'appli la verra à l'ouverture.
  raise warning 'alerte nouveau panier : %', sqlerrm;
  return new;
end $$;

drop trigger if exists t_paniers_alerte on paniers_menu;
create trigger t_paniers_alerte after insert on paniers_menu
  for each row execute function alerter_nouveau_panier();

commit;
