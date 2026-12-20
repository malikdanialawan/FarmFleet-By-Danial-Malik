# FarmFleet: project rules (always follow)

Product: Flutter Android app, marketplace for renting farm machinery in Pakistan.
Languages: English + Urdu (RTL). No voice features. No paid services.

STACK
- Flutter stable, Dart null-safety, Material 3
- State: flutter_riverpod. Routing: go_router. Feature-first folders:
  lib/core (theme, l10n, utils, widgets), lib/features/<name>/{data,domain,presentation}
- Firebase Spark only: firebase_auth, cloud_firestore, firebase_analytics, firebase_crashlytics
- NO Cloud Functions, NO Firebase Storage, NO FCM, NO paid APIs
- Images: compress client-side (flutter_image_compress, max 1080px, ~150KB), upload to
  Cloudinary unsigned preset via http. Store only URLs.
- Notifications: Firestore subcollection + flutter_local_notifications

NON-NEGOTIABLE RULES
1. Every user-facing string goes in ARB files (app_en.arb, app_ur.arb). No hard-coded text.
2. All layouts must work in LTR and RTL. Use EdgeInsetsDirectional and AlignmentDirectional.
3. Never listen to a whole collection. Every list is paginated (limit 15) with startAfterDocument.
4. Only real-time listeners: user doc, own notifications (limit 20), current booking detail.
5. Colors, text styles and spacing come only from the theme tokens. No hard-coded colors.
6. Minimum tap target 48dp. Body text min 16sp. Primary buttons 52dp tall.
7. Security-sensitive fields (role, plan, planExpiry, commissionRate) must never be
   writable by the client except via admin rules. Write Firestore rules alongside any new write path.
8. Handle loading, empty, error and offline states on every screen.
9. Prices formatted as "Rs. 4,500" in PKR. Dates "12 Jan 2025".
10. After each task: run `flutter analyze`, fix all issues, then summarize what changed.

11. Do not add packages without telling me why. Ask before big architectural changes.
LEAN MODE (always)
- Do NOT run unit tests, rule tests, or flutter build. Do NOT write new tests. 
- Run `flutter analyze` ONCE at the very end, fix only errors (ignore info/lint hints).
- Do NOT re-read files you just wrote. Do NOT print the folder tree or long summaries.
- Do NOT modify firestore.rules. If code conflicts with the rules, change the code.
- Prefer small shared widgets over duplicated screens. Keep every screen simple.
- Final reply: max 10 lines (what was built, what you were unsure about).

BRAND
Field Green #1F3D2B (primary), Harvest Ochre #E0A22E (accent), Paper #F6F3EC (background),
Bone #FFFFFF (surface), Ink #17201A (text), Clay Gray #6B6F66 (muted), Sprout #3E8E4E (success),
Rust #B4532A (warning), Irrigation Blue #2F6F8F (info).
Dark: bg #0F1A13, ochre as the single accent.
Fonts: Manrope (Latin), Noto Nastaliq Urdu (Urdu), bundled as assets, not downloaded at runtime.
Style: 12px radius, flat cards with 1px borders, no heavy shadows, subtle tonal Field Green → deeper green gradients allowed ONLY in hero headers, no glassmorphism, no neon,
no emoji as icons. Plain, respectful tone: "Add machine", not "Create listing".

DATA LAYER & FIRESTORE RULES
- `firestore.rules` is the source of truth; change code, not rules, unless I approve.
- Equipment slot-ID rule: equipment document IDs must be `"{uid}_{slot}"` where `slot` is the lowest free 1-based integer among the owner's existing equipment IDs (max slots: Free 3, Plus 15, Pro 200).
- Notification-in-same-batch rule: every booking creation/state transition (and machine request response) must write its counterparty notification in the SAME `WriteBatch`.
- Additional allowed real-time listener (alongside user doc, own notifications limit 20, and current booking detail): the open booking's `messages` subcollection (`limit 50`) while the chat screen is open.
