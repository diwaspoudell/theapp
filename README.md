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

## Real flow: missed call → text → approval

One flow is wired end to end; the rest of the app remains sample data.
Live bookings appear in Approvals labeled **LIVE**, above the sample requests.

```
Customer calls business number, no answer
  → Twilio voice webhook POST /api/twilio/voice
  → SMS text-back with booking link (or customer just replies by text)
  → booking page public/index.html (3 taps)  ── or ──  SMS reply webhook POST /api/twilio/sms
  → POST /api/bookings  (status: pending)
  → owner app Approvals (LIVE section) → tap Y
  → POST /api/bookings/[id]/approve → confirmation SMS to customer
```

### Deploy (Vercel)

1. Import this repo in Vercel (root directory = repo root; `api/` functions and
   `public/` page deploy as-is, zero dependencies, no build step).
2. Note the production URL. If it is not `https://theapp-diwas.vercel.app`,
   update the one constant `Backend.baseURL` in
   `mobile/ShopOwner/Model/Backend.swift` and ship a new TestFlight build.
3. Set env vars (Vercel → Settings → Environment Variables), then redeploy:
   - `DATABASE_URL` — Neon Postgres connection string. **Required for real
     use**: without it storage is an in-memory Map that resets on cold start.
     Table `bookings` is created automatically on first request.
   - `TWILIO_ACCOUNT_SID`, `TWILIO_AUTH_TOKEN`, `TWILIO_FROM` — without these,
     SMS sends are logged only (demo mode); the flow still works on screen.
   - `BOOKING_URL` — link sent in the text-back (defaults to the placeholder URL).
   - `FORWARD_TO` — optional owner cell: voice webhook rings it 20s first and
     only texts back if unanswered. Unset = every call treated as missed.

### Twilio setup

1. Buy a local number (Voice + SMS capable).
2. Number → Voice configuration → "A call comes in": Webhook
   `https://<deployment>/api/twilio/voice`, HTTP POST.
3. Number → Messaging configuration → "A message comes in": Webhook
   `https://<deployment>/api/twilio/sms`, HTTP POST.
4. Set the three `TWILIO_*` env vars above (`TWILIO_FROM` = the bought number,
   E.164 format e.g. `+15105550100`).
5. **A2P 10DLC**: before texting real customers at any volume, register the
   brand + campaign in Twilio (Messaging → Regulatory Compliance) or carriers
   will filter/block the texts. Trial accounts can only text verified numbers.

### Test script (exact)

1. Open `https://<deployment>/` on your phone → pick service, pick window,
   name + your mobile → Book. Expect "You're booked".
2. Open TheAppAI → Approvals → pull to refresh. Expect your booking under
   **Live requests** with a LIVE badge; footer reads "LIVE · 1 waiting".
3. Tap **Y — Confirm**. With Twilio env set, your phone gets the confirmation
   text within seconds; without it, check Vercel function logs for `[demo SMS`.
4. Call the Twilio number from your phone and let it ring out (or hang up
   after the greeting). Expect the text-back SMS with the booking link.
5. Reply to that text with e.g. "AC not cooling, tomorrow morning?".
   Pull to refresh Approvals — it appears as a LIVE request via `sms-reply`.
6. Decline it; expect the polite decline text (or demo log line).
