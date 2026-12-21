# ShopOwner (working name) — owner app for local service businesses

Native SwiftUI iOS app (iOS 17+, zero third-party dependencies) for the seamless
booked-jobs system: customer books in 3 taps with $0 due today, owner approves with
one tap, diagnosis first, quote second, pay on approval. White-label by configuration —
one codebase, per-business `BusinessConfig`.

Pipeline patterns copied from Trippy (`diwaspoudell/trippy` `mobile/`): XcodeGen project
(no checked-in `.xcodeproj`), app + widgets/Live Activity target, shared keychain group,
GitHub Actions on a Mac runner (branch = unsigned simulator compile, main/manual =
sign + TestFlight upload).

## What's in v1

- **Config-driven**: `mobile/ShopOwner/Config/BusinessConfig.swift` — name, trade, city,
  hours, vocabulary (job/visit/consult), services, diagnostic fee, home-warranty and
  maintenance-plan support, accent color. Sample configs: Giant HVAC (Fremont, default),
  Savior Plumbing (Pleasanton), Law Offices of Daniela Lungu (Pleasanton).
  Switch in-app via the gear on Today — same screens, re-skinned by config only.
- **Flows (sample data, in-memory)**: Today day sheet · Approvals (one-tap Y, moves to
  Today) · Job card (voice-note placeholder → quote options → approve → Tap to Pay
  placeholder) · Money ($0 due today / warranty trade fee / plan included) · Grow
  (unsold follow-up, recall, review asks, dormant — approved batches, stop on reply) ·
  Ask (Siri/App Intents phrases + in-app commands).
- **Payment branches**: free diagnostic check ($0 due today, fee waived with repair),
  home warranty (claim scan/manual entry placeholder, trade service fee, authorization
  status, covered vs non-covered quote split), maintenance plan included.
- **Widgets**: day-sheet widget + Live Activity (next job, jobs left, approvals waiting)
  with sample state.

## Sample vs real

Sample: all customers/jobs/prices, voice transcription, Tap to Pay, claim scanning,
Siri intents (fresh sample store), widget state, config switcher.
Real: navigation, state flow (approve → Today, batch send, quote approval), config
architecture, signing/TestFlight pipeline shape.

## Local setup

```sh
brew install xcodegen
cd mobile && xcodegen generate && open ShopOwner.xcodeproj
```

## To get it on TestFlight (Diwas)

1. **Repo**: push this folder to the new repo you created (name TBD — tell Amuse the
   name/URL). Note: the GitHub App may not be able to push
   `.github/workflows/ios-testflight.yml` (same limitation as Trippy) — if the push
   rejects the workflow file, add it manually in the GitHub web UI (Actions → New
   workflow → paste the file), or push everything else first and add the workflow after.
2. **Secrets**: in the new repo → Settings → Secrets and variables → Actions, copy the
   same four values Trippy uses: `ASC_KEY_ID`, `ASC_ISSUER_ID`, `ASC_KEY_P8`,
   `APPLE_TEAM_ID`. (Secret values can't be read back from Trippy; copy from wherever
   you stored them originally.)
3. **App Store Connect record**: create a new app with bundle ID
   `com.diwasai.theapp` (register the identifier under Certificates, Identifiers
   & Profiles first if prompted; automatic signing in CI can also create it via the API
   key, but the ASC app record itself must exist before upload). Name "ShopOwner" is a
   placeholder — pick the real product name before creating the record, since the name
   is the hard part to change later. SKU can be `shopowner-ios`.
4. Push to a branch first (unsigned compile check), then merge/push to `main` or run
   the workflow manually to sign + upload. Build numbers are `<run>.<attempt>`;
   raise `MARKETING_VERSION` in `mobile/project.yml` per release.

## Next backend steps (thin, invisible to owner)

1. Telephony/SMS: business number, missed-call text-back, follow-up sequences,
   10DLC registration + TCPA consent ledger. iOS cannot silently send SMS.
2. Scheduling/CRM: shadow calendar with buffers, qualification-before-slots,
   request-to-confirm SLA, config provisioning per shop, records export (no lock-in).
3. Payments: processor (Stripe/Square) + Tap to Pay entitlement, text-to-pay links,
   deposits only where a shop configures them.
4. Customer surface: Maps/Apple Business action → App Clip (iPhone) / web (Android),
   Wallet pass, reminders. Not in this owner app.
5. Voice: Speech framework transcription + on-device Foundation Models summary with
   plain-text fallback; warranty claim scan via VisionKit.
