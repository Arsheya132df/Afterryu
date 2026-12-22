-- Afterryu Control standalone schema.
-- Apply only to project smqamzpvlwzrddubifom (afterryu-control).
-- This schema manages generic customer quotas and subscriptions only.
-- It deliberately contains no network credentials or connection profiles.

create schema if not exists private;

create table public.netpanel_admins (
  user_id uuid primary key references auth.users(id) on delete cascade,
  created_at timestamptz not null default now()
);

create or replace function private.netpanel_is_admin()
returns boolean
language sql stable security definer
set search_path = ''
as $$
  select exists (
    select 1 from public.netpanel_admins a
    where a.user_id = (select auth.uid())
  );
$$;

revoke all on function private.netpanel_is_admin() from public, anon;
grant usage on schema private to authenticated;
grant execute on function private.netpanel_is_admin() to authenticated;

create table public.netpanel_customers (
  id uuid primary key default gen_random_uuid(),
  display_name text not null check (char_length(display_name) between 2 and 80),
  service_type text not null default 'سرویس پایه' check (char_length(service_type) between 2 and 80),
  quota_gb numeric(12,2) not null check (quota_gb > 0),
  used_gb numeric(12,2) not null default 0 check (used_gb >= 0),
  expires_at date,
  notes text not null default '' check (char_length(notes) <= 500),
  status text not null default 'active' check (status in ('active','paused','expired','quota_exhausted')),
  created_by uuid not null references auth.users(id),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table public.netpanel_plans (
  id uuid primary key default gen_random_uuid(),
  name text not null check (char_length(name) between 2 and 80),
  quota_gb numeric(12,2) not null check (quota_gb > 0),
  duration_days integer not null check (duration_days > 0),
  display_price text not null default '' check (char_length(display_price) <= 80),
  created_by uuid not null references auth.users(id),
  created_at timestamptz not null default now()
);

create table public.netpanel_usage_events (
  id uuid primary key default gen_random_uuid(),
  customer_id uuid not null references public.netpanel_customers(id) on delete cascade,
  recorded_by uuid not null references auth.users(id),
  amount_gb numeric(12,2) not null check (amount_gb > 0),
  source text not null default 'manual' check (source in ('manual','authorized_server_api','import')),
  created_at timestamptz not null default now()
);

create table public.netpanel_tickets (
  id uuid primary key default gen_random_uuid(),
  title text not null check (char_length(title) between 2 and 120),
  customer_name text not null default '' check (char_length(customer_name) <= 80),
  body text not null check (char_length(body) between 2 and 2000),
  status text not null default 'open' check (status in ('open','closed')),
  created_by uuid not null references auth.users(id),
  created_at timestamptz not null default now()
);

create index netpanel_customers_created_by_idx on public.netpanel_customers(created_by);
create index netpanel_usage_customer_created_idx on public.netpanel_usage_events(customer_id, created_at desc);
create index netpanel_tickets_created_at_idx on public.netpanel_tickets(created_at desc);

create or replace function public.netpanel_apply_usage_event()
returns trigger language plpgsql set search_path = ''
as $$
begin
  update public.netpanel_customers
  set used_gb = used_gb + new.amount_gb,
      updated_at = now(),
      status = case when used_gb + new.amount_gb >= quota_gb then 'quota_exhausted' else status end
  where id = new.customer_id;
  return new;
end;
$$;
revoke all on function public.netpanel_apply_usage_event() from public, anon, authenticated;
create trigger netpanel_usage_event_apply
after insert on public.netpanel_usage_events
for each row execute function public.netpanel_apply_usage_event();

alter table public.netpanel_admins enable row level security;
alter table public.netpanel_customers enable row level security;
alter table public.netpanel_plans enable row level security;
alter table public.netpanel_usage_events enable row level security;
alter table public.netpanel_tickets enable row level security;

create policy "Admins read own admin row" on public.netpanel_admins
for select to authenticated using (user_id = (select auth.uid()));

create policy "Admins manage customers" on public.netpanel_customers
for all to authenticated
using ((select private.netpanel_is_admin()))
with check ((select private.netpanel_is_admin()));

create policy "Admins manage plans" on public.netpanel_plans
for all to authenticated
using ((select private.netpanel_is_admin()))
with check ((select private.netpanel_is_admin()) and created_by = (select auth.uid()));

create policy "Admins read usage events" on public.netpanel_usage_events
for select to authenticated using ((select private.netpanel_is_admin()));

create policy "Admins record usage events" on public.netpanel_usage_events
for insert to authenticated
with check ((select private.netpanel_is_admin()) and recorded_by = (select auth.uid()));

create policy "Admins manage tickets" on public.netpanel_tickets
for all to authenticated
using ((select private.netpanel_is_admin()))
with check ((select private.netpanel_is_admin()) and created_by = (select auth.uid()));

grant select on public.netpanel_admins to authenticated;
grant select, insert, update, delete on public.netpanel_customers to authenticated;
grant select, insert, update, delete on public.netpanel_plans to authenticated;
grant select, insert on public.netpanel_usage_events to authenticated;
grant select, insert, update, delete on public.netpanel_tickets to authenticated;

-- First-admin bootstrap (run once in this dedicated project's SQL editor):
-- insert into public.netpanel_admins (user_id)
-- select id from auth.users where email = 'YOUR_SIGNUP_EMAIL';
