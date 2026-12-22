-- NetPanel standalone database schema
-- Apply only to a dedicated Supabase project created for NetPanel.
-- Do NOT run this against the existing Afterryu anime project.

create schema if not exists private;

create table if not exists public.netpanel_admins (
  user_id uuid primary key references auth.users(id) on delete cascade,
  created_at timestamptz not null default now()
);

create or replace function private.netpanel_is_admin()
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1
    from public.netpanel_admins a
    where a.user_id = (select auth.uid())
  );
$$;

revoke all on function private.netpanel_is_admin() from public, anon;
grant usage on schema private to authenticated;
grant execute on function private.netpanel_is_admin() to authenticated;

create table if not exists public.netpanel_customers (
  id uuid primary key default gen_random_uuid(),
  created_by uuid not null references auth.users(id),
  display_name text not null check (char_length(display_name) between 2 and 80),
  quota_bytes bigint not null check (quota_bytes > 0),
  used_bytes bigint not null default 0 check (used_bytes >= 0),
  expires_at timestamptz,
  max_devices integer not null default 1 check (max_devices between 1 and 20),
  status text not null default 'active'
    check (status in ('active', 'paused', 'expired', 'quota_exhausted')),
  notes text not null default '' check (char_length(notes) <= 500),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.netpanel_profiles (
  id uuid primary key default gen_random_uuid(),
  customer_id uuid not null references public.netpanel_customers(id) on delete cascade,
  created_by uuid not null references auth.users(id),
  label text not null check (char_length(label) between 2 and 80),
  protocol text not null check (
    protocol in ('VLESS', 'VMess', 'Trojan', 'Shadowsocks', 'WireGuard', 'OpenVPN')
  ),
  status text not null default 'draft' check (status in ('draft', 'active', 'disabled')),
  created_at timestamptz not null default now()
);

create table if not exists public.netpanel_usage_events (
  id uuid primary key default gen_random_uuid(),
  customer_id uuid not null references public.netpanel_customers(id) on delete cascade,
  recorded_by uuid not null references auth.users(id),
  bytes bigint not null check (bytes > 0),
  source text not null default 'manual'
    check (source in ('manual', 'authorized_server_api', 'import')),
  created_at timestamptz not null default now()
);

create index if not exists netpanel_customers_created_by_idx
  on public.netpanel_customers(created_by);
create index if not exists netpanel_profiles_customer_id_idx
  on public.netpanel_profiles(customer_id);
create index if not exists netpanel_usage_customer_created_idx
  on public.netpanel_usage_events(customer_id, created_at desc);

create or replace function public.netpanel_apply_usage_event()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  update public.netpanel_customers
  set used_bytes = used_bytes + new.bytes,
      updated_at = now(),
      status = case
        when used_bytes + new.bytes >= quota_bytes then 'quota_exhausted'
        else status
      end
  where id = new.customer_id;
  return new;
end;
$$;

revoke all on function public.netpanel_apply_usage_event() from public, anon, authenticated;
drop trigger if exists netpanel_usage_event_apply on public.netpanel_usage_events;
create trigger netpanel_usage_event_apply
after insert on public.netpanel_usage_events
for each row execute function public.netpanel_apply_usage_event();

alter table public.netpanel_admins enable row level security;
alter table public.netpanel_customers enable row level security;
alter table public.netpanel_profiles enable row level security;
alter table public.netpanel_usage_events enable row level security;

drop policy if exists "NetPanel admins can read their own admin record" on public.netpanel_admins;
create policy "NetPanel admins can read their own admin record"
on public.netpanel_admins for select
to authenticated
using (user_id = (select auth.uid()));

drop policy if exists "NetPanel admins manage customers" on public.netpanel_customers;
create policy "NetPanel admins manage customers"
on public.netpanel_customers for all
to authenticated
using ((select private.netpanel_is_admin()))
with check ((select private.netpanel_is_admin()));

drop policy if exists "NetPanel admins manage profiles" on public.netpanel_profiles;
create policy "NetPanel admins manage profiles"
on public.netpanel_profiles for all
to authenticated
using ((select private.netpanel_is_admin()))
with check (
  (select private.netpanel_is_admin())
  and created_by = (select auth.uid())
);

drop policy if exists "NetPanel admins read usage events" on public.netpanel_usage_events;
create policy "NetPanel admins read usage events"
on public.netpanel_usage_events for select
to authenticated
using ((select private.netpanel_is_admin()));

drop policy if exists "NetPanel admins record usage events" on public.netpanel_usage_events;
create policy "NetPanel admins record usage events"
on public.netpanel_usage_events for insert
to authenticated
with check (
  (select private.netpanel_is_admin())
  and recorded_by = (select auth.uid())
);

grant select on public.netpanel_admins to authenticated;
grant select, insert, update, delete on public.netpanel_customers to authenticated;
grant select, insert, update, delete on public.netpanel_profiles to authenticated;
grant select, insert on public.netpanel_usage_events to authenticated;

-- Bootstrap the first administrator after creating their account:
-- insert into public.netpanel_admins (user_id)
-- select id from auth.users where email = 'YOUR-ADMIN-EMAIL';
-- Run that statement manually in the dedicated project's SQL editor.
