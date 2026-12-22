# Afterryu

A Persian-first anime/manga animation and AMV editor prototype.

Live preview: https://arsheya132df.github.io/Afterryu/
Repository: https://github.com/Arsheya132df/Afterryu

## Working in the current prototype
- Import an image or video for canvas preview.
- Basic motion controls and keyframes.
- Independent transparent PNG manga-part layers with transform, pivot, opacity, and easing.
- Basic visual effects.
- Local .afterryu save/open and best-effort browser autosave.
- WebM recording of the canvas preview.
- Responsive interface, starter tutorials, and a 17-part project status page.
- Supabase anonymous sign-in flow and private cloud project save/load (project JSON snapshot limit: 3.5 MB).
- Community post submissions enter a pending-review queue.
- Per-account preset ratings.
- Private content reports and support tickets.

## Important limitations
This is not yet a professional multi-track editor. Full skeletal rigging, brush/mask/crop/text editing, multi-track video, audio mixing, MP4/H.264 export, 3D, AI segmentation, and production moderation are not complete.

Cloud projects currently store the editor snapshot in a database JSON field rather than a dedicated media asset bucket. Large projects are limited to 3.5 MB. Video projects are saved as a still-image snapshot by the current project serializer, not as editable video media. Anonymous accounts are tied to the browser's saved session; clearing browser data or switching devices can make that anonymous account inaccessible.

Community posts are queued as pending. There is not yet a moderator dashboard to approve them. Ratings are saved per account, but public aggregate ratings are not implemented. Reports and support tickets are stored privately; a staff console to review and answer them is not yet available.

## Backend and setup
The Supabase project has namespaced tables for Afterryu projects, posts, ratings, reports, support tickets, and sample presets. RLS is enabled on all six tables. Existing unrelated tables were not modified.

For cloud features to work, anonymous sign-ins must be enabled in Supabase Authentication. See docs/SETUP.md. The browser uses only the Supabase publishable key; no service-role key is shipped to the client.

A Supabase security advisor currently reports that leaked-password protection is disabled. This should be enabled in the Supabase Auth security settings before password-based accounts are introduced.

See:
- docs/ROADMAP-17.md
- docs/ARCHITECTURE.md
- docs/SETUP.md
- supabase/migrations/20261223000100_afterryu_foundation.sql
