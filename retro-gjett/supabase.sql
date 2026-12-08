-- Retro-gjett: database setup for Supabase.
-- Run once in the Supabase dashboard: SQL Editor -> New query -> paste all of this -> Run.

create table if not exists public.games (
  id          text primary key check (id ~ '^[a-z0-9]{4,40}$'),
  title       text not null check (char_length(title) between 1 and 80),
  host_id     text not null check (char_length(host_id) <= 40),
  host_name   text check (char_length(host_name) <= 40),
  phase       text not null default 'write' check (phase in ('write','guess','reveal','report')),
  players     jsonb not null default '[]'::jsonb,
  assign      jsonb not null default '[]'::jsonb,
  report      jsonb not null default '{}'::jsonb,
  created_at  timestamptz not null default now()
);

create table if not exists public.entries (
  game_id     text not null references public.games(id) on delete cascade,
  player_id   text not null check (char_length(player_id) <= 40),
  username    text not null check (char_length(username) between 1 and 40),
  good        text[] not null check (cardinality(good) = 2),
  bad         text[] not null check (cardinality(bad) = 2),
  updated_at  timestamptz not null default now(),
  primary key (game_id, player_id)
);

create table if not exists public.guesses (
  game_id     text not null references public.games(id) on delete cascade,
  player_id   text not null check (char_length(player_id) <= 40),
  picks       jsonb not null,
  updated_at  timestamptz not null default now(),
  primary key (game_id, player_id)
);

-- Anyone with the link can read and write (no login), but nobody can delete through the app's key.
alter table public.games   enable row level security;
alter table public.entries enable row level security;
alter table public.guesses enable row level security;

drop policy if exists "games read"     on public.games;
drop policy if exists "games insert"   on public.games;
drop policy if exists "games update"   on public.games;
drop policy if exists "entries read"   on public.entries;
drop policy if exists "entries insert" on public.entries;
drop policy if exists "entries update" on public.entries;
drop policy if exists "guesses read"   on public.guesses;
drop policy if exists "guesses insert" on public.guesses;
drop policy if exists "guesses update" on public.guesses;

create policy "games read"     on public.games   for select to anon, authenticated using (true);
create policy "games insert"   on public.games   for insert to anon, authenticated with check (true);
create policy "games update"   on public.games   for update to anon, authenticated using (true) with check (true);
create policy "entries read"   on public.entries for select to anon, authenticated using (true);
create policy "entries insert" on public.entries for insert to anon, authenticated with check (true);
create policy "entries update" on public.entries for update to anon, authenticated using (true) with check (true);
create policy "guesses read"   on public.guesses for select to anon, authenticated using (true);
create policy "guesses insert" on public.guesses for insert to anon, authenticated with check (true);
create policy "guesses update" on public.guesses for update to anon, authenticated using (true) with check (true);

-- Live updates, so everyone's screen follows along without reloading.
do $$
begin
  begin alter publication supabase_realtime add table public.games;   exception when duplicate_object then null; end;
  begin alter publication supabase_realtime add table public.entries; exception when duplicate_object then null; end;
  begin alter publication supabase_realtime add table public.guesses; exception when duplicate_object then null; end;
end $$;
