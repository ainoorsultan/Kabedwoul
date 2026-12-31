# Database — Supabase PostgreSQL migrations

Run these in the Supabase SQL editor **in this order** on a fresh project.
Later files depend on earlier ones. All tables use Row Level Security;
the frontend only calls RPC functions.

## Order

1. `schema.sql` — core tables (profiles, bookings, items, payments, inventory…)
2. `rpc.sql` — booking create/status/cancel functions
3. `panels.sql` — admin/collector login + panel functions
   ⚠️ Set your own admin password — repo copy says `CHANGE_ME_ADMIN_PASSWORD`
4. `fix-searchpath.sql` — pgcrypto search_path fix
5. `email-otp.sql` — login OTP functions (Brevo key in Supabase Vault)
6. `english-emails.sql` — English OTP/receipt email templates
7. `location.sql` — booking GPS pin columns
8. `referral.sql` — Eco Hero referral
9. `trust.sql` — collector name in tracking, trust features
10. `push.sql`, `push-url.sql`, `push-collector-url.sql` — Web Push
11. `aadhaar.sql` — collector Aadhaar verification (locked table)
12. `aadhaar-gate.sql` — no assignment before Aadhaar approval
13. `collector-offers.sql` — Rapido-style offers, online status
14. `offer-reminders.sql` — repeat push reminders (pg_cron)
15. `persistent-login.sql` — 90-day seller/collector sessions, dual role
16. `donations.sql` — Sadqa Jariya donation pickups
17. `ai-ml.sql` — AI rates, fake-booking scoring, security limits
18. `verify.sql` / `reload.sql` — sanity checks / schema reload

`cleanup-test*.sql` are one-off test-data cleanups — **do not run** on production.

## Rules

- Never commit real passwords, API keys, Aadhaar data or customer rows.
- Functions need `search_path = public, extensions` for pgcrypto `crypt()`.
- After changing RPCs, reload the PostgREST schema cache (`reload.sql`).


## 31 Dec 2026 UPDATE
- AI photo recognition and AI price estimate were REMOVED from the live website for now (founder decision); `ai/ai-model.json` is kept for future use and is not served by the website. Chatbot no longer quotes rates/estimates.
- Remaining live AI/systems (4): smart collector matching, fake-booking detection, English+Hinglish chatbot, security hardening.
- My Environmental Impact dashboard added: Homepage carousel slide 5 + `#impact` page, real data only (KG/pickups/donations/friends), collector weight (KG) mandatory, Eco Hero certificate PDF. Backend: `database/impact.sql`.
