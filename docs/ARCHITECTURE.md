# Afterryu — Technical Architecture

## Current state
The current prototype is a single-page HTML/CSS/JavaScript application. It renders a 1280×720 canvas in the browser and keeps most editor state in one closure. Supabase JS is loaded from a pinned CDN release; the browser client uses the publishable key and anonymous Auth. Cloud project snapshots, moderated post submissions, per-user ratings, private reports, and support tickets use namespaced Supabase tables with RLS. Existing unrelated tables are left untouched.

## Target architecture
- Client shell: TypeScript + Vite, accessible component system, Persian/English localization, responsive workspaces.
- Document model: versioned JSON scene graph; typed nodes for image, video, audio, text, shape, mask, camera, and effect; stable asset IDs; explicit migration functions.
- Timeline: track/clip model with rational frame time, keyframes, easing curves, markers, and undoable commands.
- Renderer: WebGL2 first, WebGPU when available; deterministic CPU fallback; offscreen rendering in workers; explicit resource disposal and capability detection.
- Media: browser decoding for previews; FFmpeg/WebCodecs pipeline for production export; audio graph with waveform cache and synchronized muxing.
- Persistence: local project packages first; optional authenticated cloud metadata and encrypted/private asset storage later.
- Backend: Supabase Auth, Postgres with RLS, Storage buckets with owner-scoped policies, Edge Functions for moderation and support workflows, and Realtime for notifications only after authorization is verified.
- AI: optional server-side jobs with user consent, quotas, deletion controls, and no secret keys in the browser.
- Quality: unit tests for document/timeline math, browser integration tests, visual regression, accessibility checks, security review, and export fixtures.

## Data boundaries
- Browser code may contain only a Supabase publishable key. Never ship service-role or secret keys.
- User-owned rows must use auth.uid() ownership checks in RLS.
- Reports and support messages are private to their author; moderator access must be implemented server-side and audited.
- Uploaded media must be private by default, validated by MIME and size, and never trust a client filename.
- Do not expose AI provider credentials or privileged moderation controls to the browser.

## Migration plan
1. Freeze the current project schema and add import migrations before changing the editor shell.
2. Extract pure document/timeline logic into modules and add deterministic tests.
3. Replace ad-hoc layer objects with a scene graph while preserving v1 project import.
4. Implement drawing and masks as non-destructive document nodes.
5. Introduce multi-track video/audio and proxy media.
6. Move expensive rendering/export to workers and an encoder pipeline.
7. Add authenticated cloud sync and moderation only after RLS, storage policies, and operational dashboards pass review.
