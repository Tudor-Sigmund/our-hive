-- Our Hive: database setup for Supabase
-- Paste this whole file into Supabase → SQL Editor → New query → Run.

-- Who is who (one row per person)
create table if not exists profiles (
  id uuid primary key references auth.users on delete cascade,
  who text not null unique check (who in ('him','her')),
  created_at timestamptz not null default now()
);

-- Photos and messages in the feed
create table if not exists posts (
  id uuid primary key default gen_random_uuid(),
  author uuid not null default auth.uid() references auth.users on delete cascade,
  kind text not null,
  caption text,
  photo text,
  created_at timestamptz not null default now()
);

-- Hugs, kisses, "thinking of you", "miss you"
create table if not exists nudges (
  id uuid primary key default gen_random_uuid(),
  author uuid not null default auth.uid() references auth.users on delete cascade,
  kind text not null,
  seen_at timestamptz,
  created_at timestamptz not null default now()
);

-- Daily question answers (one per person per day)
create table if not exists answers (
  id uuid primary key default gen_random_uuid(),
  author uuid not null default auth.uid() references auth.users on delete cascade,
  qday date not null,
  body text not null,
  created_at timestamptz not null default now(),
  unique (author, qday)
);

-- Chat under each daily question
create table if not exists comments (
  id uuid primary key default gen_random_uuid(),
  author uuid not null default auth.uid() references auth.users on delete cascade,
  qday date not null,
  body text not null,
  created_at timestamptz not null default now()
);

-- "Open when..." letters
create table if not exists letters (
  id uuid primary key default gen_random_uuid(),
  author uuid not null default auth.uid() references auth.users on delete cascade,
  title text not null,
  body text not null,
  opened_at timestamptz,
  created_at timestamptz not null default now()
);

-- Calendar: dates, calls and visits (the next visit drives the countdown)
create table if not exists events (
  id uuid primary key default gen_random_uuid(),
  author uuid not null default auth.uid() references auth.users on delete cascade,
  kind text not null check (kind in ('date','call','visit')),
  title text,
  day date not null,
  time text,
  minutes int,
  note text,
  created_at timestamptz not null default now()
);

-- Mood check-ins
create table if not exists moods (
  id uuid primary key default gen_random_uuid(),
  author uuid not null default auth.uid() references auth.users on delete cascade,
  emoji text not null,
  note text,
  created_at timestamptz not null default now()
);

-- ---------- Security: only signed-in users can see anything ----------
-- (Once you've both made accounts, turn OFF new sign-ups in Supabase so nobody else can join.)
alter table profiles enable row level security;
create policy "read profiles"  on profiles for select to authenticated using (true);
create policy "claim profile"  on profiles for insert to authenticated with check (id = auth.uid());

do $$
declare t text;
begin
  foreach t in array array['posts','nudges','answers','comments','letters','events','moods'] loop
    execute format('alter table %I enable row level security', t);
    execute format('create policy "read %1$s"   on %1$I for select to authenticated using (true)', t);
    execute format('create policy "write %1$s"  on %1$I for insert to authenticated with check (author = auth.uid())', t);
    execute format('create policy "update %1$s" on %1$I for update to authenticated using (true)', t);
  end loop;
end $$;

-- Deleting: your own posts, answers, comments, letters, moods; either of you can remove calendar items
create policy "delete own posts"    on posts    for delete to authenticated using (author = auth.uid());
create policy "delete own comments" on comments for delete to authenticated using (author = auth.uid());
create policy "delete own letters"  on letters  for delete to authenticated using (author = auth.uid());
create policy "delete own moods"    on moods    for delete to authenticated using (author = auth.uid());
create policy "delete events"       on events   for delete to authenticated using (true);

-- ---------- Live updates (so things appear without refreshing) ----------
alter publication supabase_realtime add table profiles, posts, nudges, answers, comments, letters, events, moods;

-- ---------- Photo storage (private bucket) ----------
insert into storage.buckets (id, name, public) values ('photos', 'photos', false) on conflict (id) do nothing;
create policy "read photos"   on storage.objects for select to authenticated using (bucket_id = 'photos');
create policy "upload photos" on storage.objects for insert to authenticated with check (bucket_id = 'photos');
create policy "delete photos" on storage.objects for delete to authenticated using (bucket_id = 'photos' and owner = auth.uid());
