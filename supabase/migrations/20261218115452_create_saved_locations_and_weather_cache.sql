create table public.saved_locations (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  name text not null,
  country_code text,
  latitude double precision not null check (latitude between -90 and 90),
  longitude double precision not null check (longitude between -180 and 180),
  created_at timestamptz not null default now(),
  unique (user_id, latitude, longitude)
);

create table public.weather_cache (
  id bigint generated always as identity primary key,
  latitude double precision not null check (latitude between -90 and 90),
  longitude double precision not null check (longitude between -180 and 180),
  data jsonb not null,
  source text not null,
  fetched_at timestamptz not null default now(),
  expires_at timestamptz not null,
  unique (latitude, longitude)
);

create index weather_cache_expires_at_idx
  on public.weather_cache (expires_at);

alter table public.saved_locations enable row level security;
alter table public.weather_cache enable row level security;

create policy "Users can read their saved locations"
  on public.saved_locations for select
  to authenticated
  using (auth.uid() = user_id);

create policy "Users can save locations"
  on public.saved_locations for insert
  to authenticated
  with check (auth.uid() = user_id);

create policy "Users can remove their saved locations"
  on public.saved_locations for delete
  to authenticated
  using (auth.uid() = user_id);
