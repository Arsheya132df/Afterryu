# Afterryu AI — provider integration checklist

## What is implemented in the public prototype
- `afterryu-ai.html`: responsive Persian chat UI, local conversation history, theme toggle, and browser speech-to-text where supported. Replies are demo text; there is no model connection.
- `ai-studio.html`: local image preview and editing (brightness, contrast, saturation, grayscale, text overlay, PNG export), plus local audio/video preview. These operations happen in the browser.
- The AI generation panel is intentionally a connection-status screen. It does not pretend to generate media.

## Required backend before real AI
1. Choose an AI provider and confirm its terms, age/account requirements, pricing, and allowed content.
2. Store provider credentials only as server-side environment secrets. Never put them in HTML, JavaScript shipped to browsers, GitHub commits, or chat messages.
3. Add authenticated server endpoints for chat, image generation, audio generation/transcription, video jobs, and file analysis. Validate MIME type, file size, prompt length, user authorization, and quotas on the server.
4. Add per-user rate limits, usage accounting, job status polling, timeouts, retries, and clear error messages.
5. For video generation, use asynchronous jobs and private object storage; do not keep large media in database rows.
6. Add consent and deletion controls for uploaded media and generated assets. Default private; short-lived signed download links.
7. Add automated tests, abuse protections, and monitoring before public launch.

## Current limitations
- No real LLM chat, web search, long-term server memory, or file understanding.
- No AI image/audio/video generation or AI video editing.
- No server-side export/transcoding pipeline.
- Browser speech recognition depends on browser support and may use the browser's own speech service.
- GitHub Pages serves static files only; it cannot safely hold provider secrets or run private AI jobs.

## Suggested deployment shape
Static GitHub Pages frontend → authenticated Supabase Edge Functions (or another server backend) → provider APIs. Secrets must be configured in the backend dashboard, not committed to this repository. Add Supabase Auth and per-user quota checks before enabling paid or metered provider calls.
