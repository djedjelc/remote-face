-- Exécuter ce script dans Supabase > SQL Editor

create table if not exists public.fb_config (
  id text primary key default 'default',
  app_id text not null,
  app_secret text not null,
  source_hash text not null,
  timezone text not null default 'Europe/Paris',
  pages jsonb not null default '[]'::jsonb,
  updated_at timestamptz not null default now()
);

-- Empêche tout accès public anonyme (le serveur utilise SUPABASE_SERVICE_ROLE_KEY)
alter table public.fb_config enable row level security;

grant usage on schema public to service_role;
grant all on table public.fb_config to service_role;

-- Créer aussi dans Supabase > Storage un bucket PUBLIC nommé : fb-temp-media
-- (ou le nom défini dans SUPABASE_STORAGE_BUCKET).
