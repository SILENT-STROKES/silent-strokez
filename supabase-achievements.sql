-- Silent Strokez Achievement Wall
-- Run this script in the Supabase SQL Editor for project ghrtybpcqbgzlowtfhpz.
create table if not exists public.studio_achievements (
  id uuid primary key default gen_random_uuid(),
  title text not null check (char_length(title) between 1 and 120),
  description text not null check (char_length(description) between 1 and 1200),
  achieved_on date not null,
  is_published boolean not null default false,
  created_by uuid not null references auth.users(id) on delete cascade,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
alter table public.studio_achievements enable row level security;

-- Explicit Data API grants; row access remains restricted by RLS.
grant select on public.studio_achievements to anon, authenticated;
grant insert, update, delete on public.studio_achievements to authenticated;
create index if not exists studio_achievements_published_date_idx
  on public.studio_achievements (is_published, achieved_on desc);
drop policy if exists "Public can read published achievements" on public.studio_achievements;
create policy "Public can read published achievements"
on public.studio_achievements for select to anon, authenticated
using (is_published = true or exists (
  select 1 from public.creator_studio_owners o where o.user_id = auth.uid()
));
drop policy if exists "Studio owners can add achievements" on public.studio_achievements;
-- Register the existing Silent Strokez owner account (no password or secret is stored here).
insert into public.creator_studio_owners (user_id)
select id from auth.users
where lower(email) = lower('sailaksh07@outlook.com')
on conflict (user_id) do nothing;

create policy "Studio owners can add achievements"
on public.studio_achievements for insert to authenticated
with check (created_by = auth.uid() and exists (
  select 1 from public.creator_studio_owners o where o.user_id = auth.uid()
));
drop policy if exists "Studio owners can update achievements" on public.studio_achievements;
create policy "Studio owners can update achievements"
on public.studio_achievements for update to authenticated
using (exists (select 1 from public.creator_studio_owners o where o.user_id = auth.uid()))
with check (created_by = auth.uid() and exists (
  select 1 from public.creator_studio_owners o where o.user_id = auth.uid()
));
drop policy if exists "Studio owners can delete achievements" on public.studio_achievements;
create policy "Studio owners can delete achievements"
on public.studio_achievements for delete to authenticated
using (exists (select 1 from public.creator_studio_owners o where o.user_id = auth.uid()));
