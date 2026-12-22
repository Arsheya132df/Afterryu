-- Afterryu backend foundation. Safe to re-run.
create table if not exists public.afterryu_projects (
 id uuid primary key default gen_random_uuid(), owner_id uuid not null references auth.users(id) on delete cascade,
 title text not null check (char_length(title) between 1 and 120), project_data jsonb not null default '{}'::jsonb,
 thumbnail_url text, created_at timestamptz not null default now(), updated_at timestamptz not null default now()
);
create index if not exists afterryu_projects_owner_updated_idx on public.afterryu_projects(owner_id, updated_at desc);
alter table public.afterryu_projects enable row level security;
drop policy if exists "Owners read own Afterryu projects" on public.afterryu_projects;
create policy "Owners read own Afterryu projects" on public.afterryu_projects for select to authenticated using ((select auth.uid()) = owner_id);
drop policy if exists "Owners create Afterryu projects" on public.afterryu_projects;
create policy "Owners create Afterryu projects" on public.afterryu_projects for insert to authenticated with check ((select auth.uid()) = owner_id);
drop policy if exists "Owners update own Afterryu projects" on public.afterryu_projects;
create policy "Owners update own Afterryu projects" on public.afterryu_projects for update to authenticated using ((select auth.uid()) = owner_id) with check ((select auth.uid()) = owner_id);
drop policy if exists "Owners delete own Afterryu projects" on public.afterryu_projects;
create policy "Owners delete own Afterryu projects" on public.afterryu_projects for delete to authenticated using ((select auth.uid()) = owner_id);

create table if not exists public.afterryu_posts (
 id uuid primary key default gen_random_uuid(), author_id uuid not null references auth.users(id) on delete cascade,
 display_name text not null default 'هنرمند Afterryu' check (char_length(display_name) between 2 and 32),
 title text not null check (char_length(title) between 3 and 90), body text not null check (char_length(body) between 3 and 1200),
 moderation_state text not null default 'pending' check (moderation_state in ('pending','published','hidden')),
 created_at timestamptz not null default now(), updated_at timestamptz not null default now()
);
create index if not exists afterryu_posts_created_idx on public.afterryu_posts(created_at desc);
alter table public.afterryu_posts enable row level security;
drop policy if exists "Public read published Afterryu posts" on public.afterryu_posts;
create policy "Public read published Afterryu posts" on public.afterryu_posts for select to anon, authenticated using (moderation_state = 'published');
drop policy if exists "Users create pending Afterryu posts" on public.afterryu_posts;
create policy "Users create pending Afterryu posts" on public.afterryu_posts for insert to authenticated with check ((select auth.uid()) = author_id and moderation_state = 'pending');
drop policy if exists "Owners edit pending Afterryu posts" on public.afterryu_posts;
create policy "Owners edit pending Afterryu posts" on public.afterryu_posts for update to authenticated using ((select auth.uid()) = author_id and moderation_state = 'pending') with check ((select auth.uid()) = author_id and moderation_state = 'pending');

create table if not exists public.afterryu_preset_ratings (
 id uuid primary key default gen_random_uuid(), user_id uuid not null references auth.users(id) on delete cascade,
 preset_key text not null check (preset_key in ('manga-glow','electric-aura','soft-motion','amv-cinematic')),
 rating smallint not null check (rating between 1 and 5), created_at timestamptz not null default now(),
 updated_at timestamptz not null default now(), unique(user_id, preset_key)
);
alter table public.afterryu_preset_ratings enable row level security;
drop policy if exists "Users read own Afterryu ratings" on public.afterryu_preset_ratings;
create policy "Users read own Afterryu ratings" on public.afterryu_preset_ratings for select to authenticated using ((select auth.uid()) = user_id);
drop policy if exists "Users add own Afterryu ratings" on public.afterryu_preset_ratings;
create policy "Users add own Afterryu ratings" on public.afterryu_preset_ratings for insert to authenticated with check ((select auth.uid()) = user_id);
drop policy if exists "Users update own Afterryu ratings" on public.afterryu_preset_ratings;
create policy "Users update own Afterryu ratings" on public.afterryu_preset_ratings for update to authenticated using ((select auth.uid()) = user_id) with check ((select auth.uid()) = user_id);

create table if not exists public.afterryu_reports (
 id uuid primary key default gen_random_uuid(), reporter_id uuid not null references auth.users(id) on delete cascade,
 content_type text not null check (content_type in ('post','preset','profile','other')), content_id uuid,
 reason text not null check (char_length(reason) between 5 and 500),
 status text not null default 'open' check (status in ('open','reviewing','resolved','dismissed')), created_at timestamptz not null default now()
);
alter table public.afterryu_reports enable row level security;
drop policy if exists "Users submit Afterryu reports" on public.afterryu_reports;
create policy "Users submit Afterryu reports" on public.afterryu_reports for insert to authenticated with check ((select auth.uid()) = reporter_id);
drop policy if exists "Users view own Afterryu reports" on public.afterryu_reports;
create policy "Users view own Afterryu reports" on public.afterryu_reports for select to authenticated using ((select auth.uid()) = reporter_id);

create table if not exists public.afterryu_support_tickets (
 id uuid primary key default gen_random_uuid(), user_id uuid not null references auth.users(id) on delete cascade,
 category text not null check (category in ('technical','learning','feature','bug','other')),
 subject text not null check (char_length(subject) between 3 and 100), message text not null check (char_length(message) between 10 and 2000),
 status text not null default 'open' check (status in ('open','in_progress','answered','closed')),
 created_at timestamptz not null default now(), updated_at timestamptz not null default now()
);
alter table public.afterryu_support_tickets enable row level security;
drop policy if exists "Users create own Afterryu tickets" on public.afterryu_support_tickets;
create policy "Users create own Afterryu tickets" on public.afterryu_support_tickets for insert to authenticated with check ((select auth.uid()) = user_id);
drop policy if exists "Users view own Afterryu tickets" on public.afterryu_support_tickets;
create policy "Users view own Afterryu tickets" on public.afterryu_support_tickets for select to authenticated using ((select auth.uid()) = user_id);

create table if not exists public.afterryu_presets (
 preset_key text primary key check (preset_key in ('manga-glow','electric-aura','soft-motion','amv-cinematic')),
 title text not null, description text not null, settings jsonb not null default '{}'::jsonb,
 is_published boolean not null default true, created_at timestamptz not null default now()
);
alter table public.afterryu_presets enable row level security;
drop policy if exists "Public read published Afterryu presets" on public.afterryu_presets;
create policy "Public read published Afterryu presets" on public.afterryu_presets for select to anon, authenticated using (is_published = true);

grant select on public.afterryu_posts, public.afterryu_presets to anon, authenticated;
grant insert, select, update, delete on public.afterryu_projects to authenticated;
grant insert, select, update on public.afterryu_posts to authenticated;
grant select, insert, update on public.afterryu_preset_ratings to authenticated;
grant insert, select on public.afterryu_reports to authenticated;
grant insert, select on public.afterryu_support_tickets to authenticated;
insert into public.afterryu_presets(preset_key,title,description,settings) values
('manga-glow','Manga Glow','درخشش بنفش برای پنل‌های مانگا','{"effect":"glow","intensity":0.65}'::jsonb),
('electric-aura','Electric Aura','هاله انرژی الکتریکی','{"effect":"electric","intensity":0.7}'::jsonb),
('soft-motion','Soft Motion','حرکت نرم برای اجزای چهره','{"speed":38,"intensity":25,"ease":"ease-in-out"}'::jsonb),
('amv-cinematic','AMV Cinematic','ظاهر سینمایی برای تدوین','{"effect":"light","contrast":1.12}'::jsonb)
on conflict (preset_key) do nothing;
