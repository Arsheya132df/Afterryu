# Afterryu Control — quota and subscription manager

Afterryu Control is a Persian RTL dashboard for managing customer records, generic service plans, manually recorded quota usage, subscription expiry, reports, and support tickets. It does not create connection profiles, credentials, or network access.

## Supabase backend

A dedicated Supabase project has been created for this dashboard:

- Project: `afterryu-control`
- Project ref: `smqamzpvlwzrddubifom`
- Region: `eu-central-1`
- API URL: `https://smqamzpvlwzrddubifom.supabase.co`

The database schema is in `supabase/netpanel/schema.sql`. It creates administrator-only tables for customers, plans, usage events, and support tickets. Row Level Security is enabled on every exposed table. The `netpanel-usage` Edge Function is deployed with JWT verification enabled.

**Never put a Supabase secret/service-role key in the browser or in Git.** The frontend may use only the publishable key and authenticated user sessions.

## First administrator setup

1. Open the dashboard and create an account using an email address you control.
2. Confirm the email if Supabase Auth asks for it, then sign in.
3. In the Supabase SQL Editor for this dedicated project, run this once, replacing the email with the exact signup email:

```sql
insert into public.netpanel_admins (user_id)
select id from auth.users
where email = 'YOUR_SIGNUP_EMAIL'
on conflict (user_id) do nothing;
```

4. Sign out and sign in again. The dashboard should then be able to read and manage records.

Do not send account passwords or verification codes in chat.

## Current limitations

- Usage is manually entered or imported; automatic live metering requires an API from a server/service you own or are authorized to administer.
- No payment processing or customer-facing portal is configured.
- The backend stores generic quota/service metadata only, not passwords, private keys, or network connection strings.
- The existing anime-site Supabase project is separate and must not be modified by this app.

## Local development

Open `index.html` in a modern browser. Configure the Supabase project URL and publishable key in the frontend's public configuration constants. Only the publishable key belongs there; never use a secret/service-role key.
