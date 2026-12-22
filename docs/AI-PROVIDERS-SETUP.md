# Afterryu AI deployment and provider setup

The Supabase backend and static frontend are separate. Do not put provider keys in GitHub Pages or browser JavaScript.

## Supabase project
- Project ref: `smqamzpvlwzrddubifom`
- Function: `afterryu-core` (JWT verification enabled)
- Private Storage bucket: `afterryu-private`
- Tables: profiles, conversations, messages, memories, assets, usage events, per-user limits. RLS is enabled.
- Public client uses only the Supabase publishable key.

## 1. Create the first owner/admin
1. Open the published site and create your own account at `account.html`.
2. After signing in, open `setup-admin.html` and copy the SQL it displays.
3. In Supabase Dashboard → SQL Editor, execute that SQL while signed in as the project owner.
4. Return to the app and open Admin. Never add arbitrary users as admins.

## 2. Configure secrets
In Supabase Dashboard → Project Settings → Edge Functions → Secrets (or Edge Functions → Secrets), add secrets there. Never commit them to the repository or paste them into a public chat.

Required for model-backed chat, image, audio and text-file analysis:
- `AFTERYU_AI_API_KEY`: API key for an OpenAI-compatible provider.
- `AFTERYU_AI_BASE_URL`: optional; defaults to `https://api.openai.com/v1`.
- `AFTERYU_CHAT_MODEL`: optional; defaults to `gpt-4.1-mini`.
- `AFTERYU_IMAGE_MODEL`: optional; defaults to `gpt-image-1`.
- `AFTERYU_TTS_MODEL`: optional; defaults to `gpt-4o-mini-tts`.
- `AFTERYU_TRANSCRIBE_MODEL`: optional; defaults to `gpt-4o-mini-transcribe`.

For web search:
- `TAVILY_API_KEY`: server-side search provider key.

For video:
- `AFTERYU_VIDEO_API_URL`: provider's create-job endpoint.
- `AFTERYU_VIDEO_API_KEY`: provider key.
The video adapter currently sends JSON `{prompt,duration,aspect_ratio}` and returns the provider job object. Polling, final output download and provider-specific callbacks need to be added for the selected provider.

Supabase supplies `SUPABASE_URL`, `SUPABASE_ANON_KEY`, and `SUPABASE_SERVICE_ROLE_KEY` to the Edge Function runtime. Do not add these to client code. If your project runtime does not expose one of these, configure it through Supabase's managed function environment, not the public repo.

## 3. Enable per-user features
New accounts default to chat, web search and text-file analysis. Image, video and audio generation are disabled by default to avoid unexpected metered API usage. After configuring a provider, sign in as admin and enable selected features for a user in `admin.html`. Admin accounts bypass feature flags but still use provider credentials.

## 4. Current scope and known limitations
- Chat: real provider request through a JWT-protected Edge Function once provider secrets are configured.
- Memory: user-saved memories are stored privately and included as context in subsequent chat calls. This is explicit saved memory, not automatic extraction yet.
- Search: live search through Tavily once its secret is configured.
- Image: provider request through an OpenAI-compatible image endpoint.
- Audio: speech generation and transcription through provider audio endpoints.
- File analysis: text, Markdown, CSV and JSON files up to 20 MB from private storage. PDF, Office documents, images and video need a specialized extractor/model adapter.
- Video: create-job adapter only; provider-specific polling/output handling is not yet implemented.
- Usage: daily unit counters and feature flags; provider billing is separate and must be monitored at the provider.
- Account: email/password Supabase Auth. Configure the GitHub Pages URL in Supabase Auth → URL Configuration → Redirect URLs if email confirmation redirects are used.

## 5. Safe operation
Use a trusted adult's help before enabling paid APIs or entering billing details. Set low quotas, test with small requests, and keep uploaded content private. Never publish API keys, service-role keys, passwords, or recovery codes.
