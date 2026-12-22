# Afterryu

A Persian-first anime/manga animation and AMV editor prototype.

Live preview: https://arsheya132df.github.io/Afterryu/
Repository: https://github.com/Arsheya132df/Afterryu

## What works in the current prototype
- Import an image or video for canvas preview.
- Basic motion controls and keyframes.
- Independent transparent PNG manga-part layers with transform, pivot, opacity, and easing.
- Basic visual effects.
- Local project save/open and best-effort browser autosave.
- WebM recording of the canvas preview.
- Responsive interface and starter tutorials.

## Important limitations
This is not yet a professional multi-track editor. Full skeletal rigging, brush/mask/crop/text editing, multi-track video, audio mixing, MP4/H.264 export, 3D, AI segmentation, cloud project sync, and production moderation are not complete. Some hub pages are currently local-only demonstrations.

## Backend
The Supabase project has namespaced tables for Afterryu projects, posts, ratings, reports, support tickets, and sample presets. RLS is enabled. The frontend auth/data connection and moderator workflows are not yet wired. Existing unrelated tables are not modified.

See docs/ROADMAP-17.md, docs/ARCHITECTURE.md, and supabase/migrations/20261223000100_afterryu_foundation.sql.
