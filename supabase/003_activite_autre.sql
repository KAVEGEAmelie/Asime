-- =====================================================================
-- Asime — migration 003 : « Ce que je vends » → choix « Autre » libre
-- À exécuter APRÈS 002_conformite_cahier.sql, dans Supabase > SQL Editor, puis "Run".
-- =====================================================================
alter type activite_boutique add value if not exists 'autre';

alter table boutiques
  add column activite_autre text check (char_length(activite_autre) between 2 and 40); -- rempli seulement si activite = 'autre'
