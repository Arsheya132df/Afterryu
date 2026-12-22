# Afterryu — Roadmap 17

This document separates what exists today from what still needs engineering. A visible control is not considered implemented until it performs its advertised action and is tested.

| # | Area | Current status | Next engineering milestone |
|---|---|---|---|
| 1 | Core Engine | Partial | Deterministic scene graph, render scheduler, worker rendering. |
| 2 | Manga Animation | Partial | Parent/child rig, bones, mesh deformation, onion skin, curve editor. |
| 3 | Drawing & Image Tools | Not complete | Non-destructive brush, eraser, crop, transform, vector text, masks, selection. |
| 4 | VFX | Basic prototype | Parameterized effect graph, particle system, compositing modes, GPU shaders. |
| 5 | Video / AMV Editing | Not complete | Multi-track clips, trimming, transitions, speed curves, proxy playback. |
| 6 | Audio / Music | Not complete | Audio tracks, waveform, gain, fades, beat markers, sync, mixed export. |
| 7 | Professional UI | Partial | Dockable panels, workspaces, resizable timeline, accessibility, localization parity. |
| 8 | Project / File Management | Partial; cloud snapshot sync added | Versioned schema, separate asset storage, migrations, large-project sync, robust recovery. |
| 9 | Export | Basic WebM | Render queue, selectable frame rate/size, audio muxing, MP4/H.264 pipeline. |
| 10 | AI Tools | Not implemented | Opt-in segmentation, inpainting, motion assistance, privacy/cost controls. |
| 11 | Effects / Presets / Templates | Samples only | Importable preset assets, validation, preview thumbnails, versioning. |
| 12 | Camera / 3D | Not implemented | 2.5D camera, depth layers, parallax, then optional 3D scene support. |
| 13 | Device Compatibility | Responsive UI only | Capability detection, memory-aware quality, touch/stylus input, device test matrix. |
| 14 | Advanced Pro Tools | Not implemented | Graph editor, expressions, color management, scopes, batch render, plugin API. |
| 15 | Security / Stability | RLS + anonymous auth client wired; setup still required | Enable anonymous sign-in, CAPTCHA/rate limits, moderation workflow, upload validation, automated tests, backups. |
| 16 | Social / Future Features | Post submissions, per-user ratings, private reports/support wired | Moderator/staff console, public rating aggregates, comments, follows, cloud presets, notifications. |
| 17 | In-app Education | Basic tutorials exist | Interactive guided lessons, practice assets, progress tracking, searchable help. |

## Current prototype capabilities
- Image/video import into a 1280×720 canvas preview.
- Basic sway animation and simple keyframes.
- Independent transparent PNG part layers with transform, opacity, pivot, and easing.
- Basic visual effects.
- Local project save/open, browser autosave attempt, and keyboard shortcuts.
- Browser-based WebM recording of the canvas preview.
- Responsive layout, language toggle, learning cards, and local-only community/rating/report/support demos.

## Newly connected backend actions
- Cloud project snapshots can be saved and reopened for the current anonymous account (3.5 MB cap).
- Community submissions are stored as pending and are not public until approved.
- Preset ratings are stored per account; public averages are not available yet.
- Reports and support tickets are stored privately for the submitting account.

## Explicit limitations
The current canvas renderer is not a full nonlinear editor, full rigging system, drawing application, 3D compositor, or professional export pipeline.
