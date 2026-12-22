# Afterryu Control — quota and subscription manager

The public frontend in `index.html` is a browser-local demonstration for managing customers, service plans, allowance totals, expiry dates, internal support tickets, and CSV/JSON exports.

## Current frontend behavior

- Responsive Persian RTL dashboard for mobile and desktop.
- Customer records with service category, quota, manually entered usage, expiry date, and internal note.
- Manual usage edits and subscription renewal.
- Service plan creation and removal.
- Basic operational reports, customer CSV export, JSON backup, and JSON restore.
- Internal support-ticket list with open/closed state.

## Important limitations

- The frontend stores data in the current browser's `localStorage`. It is not a shared database.
- Usage is manually entered; there is no live metering or server integration.
- There is no production login, multi-admin access control, payment processing, or remote customer portal.
- Do not enter passwords, private keys, payment details, or other secrets into this demo.
- The frontend does not generate network connection profiles or access credentials.

## Backend scaffold status

The files under `supabase/` are an un-deployed earlier quota/usage backend scaffold. They are not connected to the frontend. The existing Supabase project used by the anime website must remain separate and must not receive these migrations.

Before using any backend in production, create a dedicated project, review and adapt the schema to the generic service/plan model, configure authentication and RLS, and test with non-sensitive sample data. Never place a service-role key in browser code.

## Local testing

Open `index.html` in a modern browser. Data remains in that browser only. Use Settings → JSON backup before clearing browser data.
