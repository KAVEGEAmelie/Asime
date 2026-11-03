-- Asime — 004 : stockage des photos (produits, logo) et suppression du compte.
-- À coller dans Supabase > SQL Editor > New query, puis Run (après 002 et 003).
--
-- Rangement : photos/<id de la boutique>/<id>.webp
-- Lecture publique (le menu public affiche les photos), écriture par la propriétaire
-- dans le dossier de sa boutique uniquement. WebP, 200 Ko max (cahier §7.3).

begin;

insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('photos', 'photos', true, 204800, array['image/webp'])
on conflict (id) do update
  set public = excluded.public,
      file_size_limit = excluded.file_size_limit,
      allowed_mime_types = excluded.allowed_mime_types;

-- Le premier dossier du chemin est-il une boutique de l'utilisatrice ?
create or replace function public.photo_de_ma_boutique(chemin text) returns boolean
language sql stable security definer set search_path = public as $$
  select coalesce(
    (storage.foldername(chemin))[1] ~ '^[0-9a-f-]{36}$'
      and est_ma_boutique(((storage.foldername(chemin))[1])::uuid),
    false);
$$;

drop policy if exists photos_lecture on storage.objects;
drop policy if exists photos_ajout on storage.objects;
drop policy if exists photos_modif on storage.objects;
drop policy if exists photos_suppr on storage.objects;

-- Lister ses fichiers (nécessaire pour les supprimer avec le compte).
create policy photos_lecture on storage.objects for select to authenticated
  using (bucket_id = 'photos' and public.photo_de_ma_boutique(name));

create policy photos_ajout on storage.objects for insert to authenticated
  with check (bucket_id = 'photos' and public.photo_de_ma_boutique(name));

create policy photos_modif on storage.objects for update to authenticated
  using (bucket_id = 'photos' and public.photo_de_ma_boutique(name))
  with check (bucket_id = 'photos' and public.photo_de_ma_boutique(name));

create policy photos_suppr on storage.objects for delete to authenticated
  using (bucket_id = 'photos' and public.photo_de_ma_boutique(name));

-- ---------- Supprimer mon compte (cahier §10.2, exigé par Apple et Google) ----------
-- Efface l'utilisatrice ; la boutique et toutes ses données suivent (on delete cascade).
-- L'appli supprime ses photos du stockage juste avant.
create or replace function public.supprimer_mon_compte() returns void
language plpgsql security definer set search_path = public as $$
begin
  if auth.uid() is null then
    raise exception 'Non connectée';
  end if;
  delete from auth.users where id = auth.uid();
end $$;
revoke all on function public.supprimer_mon_compte() from public, anon;
grant execute on function public.supprimer_mon_compte() to authenticated;

commit;
