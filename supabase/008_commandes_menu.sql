-- Asime — 008 : une commande passée sur le menu arrive toute seule dans l'appli.
-- À coller dans Supabase > SQL Editor > New query, puis Run (après 007).
--
-- Avant : le panier restait à « importer » à la main dans l'appli.
-- Maintenant, envoyer_panier crée aussi la cliente (ou retrouve la sienne), la commande
-- « En attente » et ses articles ; la synchronisation les amène dans l'onglet Commandes.
-- Le message WhatsApp part toujours vers la vendeuse, avec le même numéro de commande.

begin;

drop function if exists envoyer_panier(text, text, mode_remise, text, text, jsonb);

create or replace function envoyer_panier(
  p_slug text, p_prenom text, p_remise mode_remise, p_adresse text, p_note text, p_articles jsonb,
  p_telephone text default null
) returns text
language plpgsql security definer set search_path = public as $$
declare
  v_boutique uuid;
  v_articles jsonb := '[]';
  v_total    integer := 0;
  v_numero   text;
  v_quantite integer;
  v_tel      text;
  v_chiffres text;
  v_cliente  uuid;
  v_commande uuid;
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

  -- Numéro WhatsApp de la cliente (facultatif) : 8 chiffres = Togo.
  v_chiffres := regexp_replace(coalesce(p_telephone, ''), '\D', '', 'g');
  v_tel := case
    when char_length(v_chiffres) = 8 then '+228' || v_chiffres
    when char_length(v_chiffres) between 9 and 15 then '+' || v_chiffres
    else null
  end;

  -- Prix et disponibilité relus dans le catalogue : la page ne peut pas les imposer.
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

  -- La cliente : par son numéro, sinon la seule fiche à ce prénom, sinon une nouvelle fiche.
  if v_tel is not null then
    select id into v_cliente from clientes
      where boutique_id = v_boutique and telephone = v_tel and not supprime
      order by created_at limit 1;
  end if;
  if v_cliente is null then
    select min(id::text)::uuid into v_cliente from clientes
      where boutique_id = v_boutique and not supprime and lower(trim(nom)) = lower(p_prenom)
        and (v_tel is null or telephone is null)
      having count(*) = 1;
  end if;
  if v_cliente is null then
    insert into clientes (boutique_id, nom, telephone) values (v_boutique, p_prenom, v_tel)
      returning id into v_cliente;
  elsif v_tel is not null then
    update clientes set telephone = v_tel where id = v_cliente and telephone is null;
  end if;

  -- La commande et ses articles (le total est recalculé par les triggers).
  insert into commandes (boutique_id, cliente_id, statut, remise, adresse, numero, note, paiement_prevu)
    values (v_boutique, v_cliente, 'en_attente', p_remise,
            case when p_remise = 'livraison' then nullif(trim(p_adresse), '') end,
            v_numero, nullif(trim(p_note), ''), 'plus_tard')
    returning id into v_commande;
  insert into lignes_commande (commande_id, boutique_id, produit_id, nom_produit, quantite, prix_unitaire)
    select v_commande, v_boutique, (x->>'produit_id')::uuid, x->>'nom', (x->>'quantite')::integer, (x->>'prix_unitaire')::integer
    from jsonb_array_elements(v_articles) x;

  insert into paniers_menu (boutique_id, numero, prenom, remise, adresse, note, articles, total, commande_id)
  values (v_boutique, v_numero, p_prenom, p_remise, nullif(trim(p_adresse), ''), nullif(trim(p_note), ''),
          v_articles, v_total, v_commande);
  return v_numero;
end $$;

revoke all on function envoyer_panier(text, text, mode_remise, text, text, jsonb, text) from public;
grant execute on function envoyer_panier(text, text, mode_remise, text, text, jsonb, text) to anon, authenticated;

commit;
