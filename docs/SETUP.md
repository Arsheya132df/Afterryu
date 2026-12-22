# Afterryu setup notes

## Enable anonymous sign-ins

The web editor intentionally uses an anonymous Supabase account for its first cloud session, so users do not need to enter an email address or other personal information.

1. Open the [Afterryu Supabase Authentication providers page](https://supabase.com/dashboard/project/jrkrsixgeghuelfufcdu/auth/providers).
2. Open the Anonymous sign-in provider settings.
3. Enable **Allow anonymous sign-ins** and save.
4. Reload the Afterryu website and open **فضای ابری**.

If anonymous sign-ins are disabled, the app shows an explanatory error instead of silently falling back to local-only behavior.

## Important account limitation

An anonymous account is stored in the browser session. Clearing browser data, signing out, or moving to another device can make that account and its cloud projects inaccessible. A future release should add a safe account-linking flow before relying on cloud storage for important work.

## Current storage limits

- Cloud project snapshot payloads are capped at 3.5 MB in the browser.
- Media is currently embedded in the project JSON snapshot; there is no dedicated private Storage bucket yet.
- A video asset is serialized as a still frame by the current snapshot serializer.
- Do not use cloud save as the only copy of important work; keep a local .afterryu backup.

## Moderation and support

Community posts are stored as pending. A moderator dashboard and secure moderation action are not yet deployed. Reports and support tickets are private to the submitting account; staff review tools are still future work.

## Security

- Only the publishable Supabase key is used in the public browser.
- Service-role keys must never be added to index.html or any public repository file.
- Enable CAPTCHA / appropriate abuse controls before allowing unrestricted anonymous account creation.
- The Supabase security advisor currently flags leaked-password protection as disabled. Enable it before adding password-based accounts.
