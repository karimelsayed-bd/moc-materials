# MOC Phase 1 deployment checklist

## Release and scope

- [x] Verify the eight public routes, keyboard navigation basics, mobile/desktop layout, images, catalogue interactions, and no network submission on preview forms. The catalogue data and case examples are illustrative. Keep the consulting site unchanged.
- [x] Apply `hosted/migrations/002_moc_platform.sql` to the dedicated MOC Materials Test project after the original owner workspace migration. The new platform schema is private, with no signup or access grants. A small category taxonomy is the only business data seeded; no architecture firms or professional contacts are seeded.
- [x] Verify all 23 new tables have RLS, all existing tables in the public schema have RLS, direct anonymous access is blocked, and only the existing owner can read the inbox. Run `phase1/tests/live-database-smoke.sql` to confirm a synthetic round-trip and rollback after migrations.
- [ ] Run the owner inbox against the deployed Worker, signed out and signed in, on phone and desktop. Confirm prior workspace and sample requests still load.
- [ ] Before staging future migrations: snapshot separately, confirm the target project and migration order, run tests in an isolated database, examine query plans against a representative synthetic load, and verify the minimum grants. Never import the architecture list to test performance.

## Worker and database environment

| Name | Location | Handling |
| --- | --- | --- |
| `EXPECTED_HOST` | Worker variable | Exact verified private workspace hostname. Do not wildcard production or previews. |
| `SUPABASE_URL` | Worker variable | Exact dedicated Supabase HTTPS project origin. |
| `SUPABASE_PUBLISHABLE_KEY` | Worker configuration | Publishable key only. The owner Worker uses the already verified browser session and respects database access controls. |
| `OWNER_UUID` | Worker configuration | Match the existing authorized owner subject; do not enroll new owners through configuration alone. |
| `ASSETS` | Worker binding | Current private test app assets. Requests must run through the Worker gate before asset serving. |
| `SUPABASE_SERVICE_ROLE_KEY` or an equivalent server-only secret key | Future dedicated intake relay only | Never inject into public JS, Git, analytics, logs, URLs or the owner UI. Set access and rotation before using the relay. |

- [ ] The Worker uses Auth and PostgREST over HTTPS, not a direct database socket. If a future background worker connects to Postgres, get the **Transaction pooler** connection settings from the dedicated project's Connect dialog, require TLS, disable driver prepared-statement caching where unsupported by transaction pooling, and use a dedicated least-privilege DB credential. Keep migrations on a supported direct/session route rather than reusing web request credentials.
- [ ] Configure a verified sender and custom SMTP in Supabase for production auth mail. Set production redirect allowlists and test throttling, sender authentication, confirmation/reset links, deliverability and recovery with opted-in test users before enabling signup. Do not send third-party mail as part of this release.
- [ ] Confirm which backup and PITR options the target plan offers, set retention and recovery objectives, test restoration to a separate project and document measured recovery time. Obtain approval before any paid upgrade. Never assume a successful backup before a restore drill.
- [ ] Set server-side protection for login and any future public mutation endpoints, log request IDs and coarse errors without PII, verify metrics and alert thresholds, and run burst and concurrency tests. The pilot accepts no public writes yet.

## Conditions for real pilot intake and later portals

1. Obtain and publish the confirmed legal controller name, privacy/rights contact email and retention period. Review the notice purpose, lawful basis, recipients/transfers, rights and contact details with the controller. Set a version for the exact published notice.
2. Put a limited, validated server relay in front of the existing pilot write function, with request size limits, rate limiting, bot controls and a stable idempotency key reused across retries. Keep the database flag off until the relay, notice and public copy are deployed and tested together. Verify a positive confirmation only after the database acknowledges the write; never convert an unavailable service into an apparent success.
3. Before accepting real PII, implement field protection and secret/key rotation, scheduled expiry deletion (a deadline or filtered inbox is not deletion), documented suppression handling, a rights workflow for reviewable export/correction/deletion, and audit retention. Require review before collecting or importing any architect data.
4. Create private document buckets with allowed MIME types and size caps, restrictive RLS, and approved asset-only signed URLs. Test cross-team and expired URL denial, and scan documents before approved publication. No production asset intake has been opened.
5. Build separate invitation-only brand and architect sessions and tenant-scoped policies before onboarding external users. Role tables alone do not confer access. Test one account per role across two separate tenants. Turn on signup only after server sessions, reset limits, profile/audit lifecycle and deletion workflows pass.
6. Add a verified queue and event idempotency when there are real background jobs, not empty billing or webhook endpoints. Do not add payment handling to this phase.
7. Before claiming production readiness: run WCAG 2.1 AA manual and automated review, real-device accessibility and performance tests, measured CLS and latency budgets, strict type-checking of the chosen application layer, tenant isolation regression, load tests and restore drill.

## Rollback

- Public: restore the previous Cloudflare Pages production deployment, then verify all eight routes and confirm preview forms are still non-transmitting.
- Owner Worker: roll back to the last healthy deployment version and verify signed-out denial and signed-in sample workspace. A Worker rollback does not require dropping the additive database schema.
- Intake: if a later release enables it, turn off the database gate first, then revert the public form. Preserve any collected records under the approved retention and rights procedure. Never run a destructive rollback against an unverified target.
