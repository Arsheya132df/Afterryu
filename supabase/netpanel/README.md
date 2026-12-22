# NetPanel backend setup

This folder is a backend scaffold for the NetPanel quota and customer-management dashboard.

## Important separation

The existing Supabase project connected to Afterryu is used by the anime website. Do not apply this schema there. Create a separate Supabase project dedicated to NetPanel before deploying anything.

## Included

- `schema.sql`: customer quotas, usage ledger, profile metadata, administrator membership, and RLS policies.
- `../functions/netpanel-usage/index.ts`: authenticated endpoint for recording usage events. The database trigger updates the customer's cumulative byte count.
- `../config.toml`: Edge Function JWT verification remains enabled.

The profile table intentionally stores protocol labels and status only. It does not store private keys, passwords, raw connection strings, or issue working VPN access credentials.

## Dedicated project setup

1. Create a separate Supabase project for NetPanel.
2. In its SQL Editor, run `schema.sql`.
3. Create an Auth account for the panel administrator.
4. Insert that account's UUID into `public.netpanel_admins` using the bootstrap SQL comment at the end of the schema.
5. Set the Edge Function secrets `SUPABASE_URL` and `SUPABASE_PUBLISHABLE_KEY` for the dedicated project.
6. Deploy `netpanel-usage` with JWT verification enabled.
7. Connect the frontend using the dedicated project's URL and publishable key. Never put a secret/service-role key in browser code.

## Usage measurement

The endpoint accepts a positive byte count and a customer ID. It records an auditable usage event. The source can be `manual`, `import`, or `authorized_server_api`; selecting the latter does not itself connect a server. Real traffic totals require a supported API from a server you own or are authorized to administer.

## Security notes

All application tables have RLS enabled. Only authenticated users listed in `netpanel_admins` can manage customers and profile metadata or record/read usage. The first admin must be bootstrapped by the project owner in the dedicated project's SQL editor.
