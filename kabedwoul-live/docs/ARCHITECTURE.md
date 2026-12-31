# KABEDWOUL — Architecture & Developer Notes

## System diagram (text)

```
Seller / Collector / Admin (phone browser, PWA)
        │  HTTPS
        ▼
Cloudflare Pages ── serves index.html, manifest, service worker
        │  Supabase JS/RPC calls (anon key + RLS)
        ▼
Supabase PostgreSQL ── tables + RPC functions (all business logic)
        ├── pg_net → Brevo API (OTP + receipt emails)
        └── pg_net → Cloudflare Worker (Web Push to phones)
```

## Key design decisions

1. **Single-file frontend** — no framework/build. Fast on low-end phones,
   trivial deploys, one file to back up. Trade-off: large file (~2.6 MB with
   embedded photos/ringtone); keep images compressed.
2. **RPC-only backend** — tables have RLS with no broad public policies.
   The frontend can only call named functions (`create_booking2`,
   `collector_submit_payment`, `admin_assign`, …), each validating inputs.
3. **Email OTP first** — free via Brevo. WhatsApp OTP is the planned upgrade
   when budget allows; payment OTP display in My Bookings must be removed then.
4. **Rapido-style offers** — new booking is offered to all online +
   Aadhaar-approved collectors (nearest first when GPS is available, 30s
   head start). First accept wins atomically in SQL. No accept ≠ cancelled:
   booking waits, admin assigns manually.
5. **Aadhaar gate** — collectors cannot receive pickups until admin approves
   Aadhaar verification (number checksum + photo review; not UIDAI API).
6. **AI systems** — smart collector matching, fake-booking detection,
   English+Hinglish chatbot and security limits run free in the browser
   and SQL; no paid AI API.
7. **Persistent sessions** — seller/collector sessions last 90 days (sliding),
   stored per-role so one person can be both seller and collector.
   Admin is memory-only and asks the password every time.

## Data model (core tables)

- `profiles` — sellers & collectors (role-scoped unique email/mobile)
- `bookings` + `booking_items` — pickup requests, categories, quantities, GPS pin
- `payments` — amount + OTP verification state
- `collector_aadhaar` — locked verification records (admin-only access)
- `donations` + `donation_declines` — Sadqa Jariya pickups
- `login_otps`, `app_sessions`, `app_settings` — auth & config
- `push_subscriptions` — Web Push endpoints per user/device
- inventory / resale / expenses — profit tracking for admin

## Where to change what

| Want to change… | Edit |
|---|---|
| Any screen, text, button, flow | `website/index.html`, then redeploy |
| Scrap categories / booking rules | `index.html` + relevant `database/*.sql` RPC |
| OTP email wording | `database/english-emails.sql` |
| Collector offer / ringtone behaviour | `index.html` offer overlay + `database/collector-offers.sql` |

## Known limits (honest list)

- Web app cannot ring full-screen on a locked phone like a native app;
  push + tap opens the ringing offer. Native app is a future phase.
- Brevo free tier (300 emails/day) is the first scaling bottleneck.


## 31 Dec 2026 UPDATE
- Remaining live AI/systems (4): smart collector matching, fake-booking detection, English+Hinglish chatbot, security hardening.
- My Environmental Impact dashboard added: Homepage carousel slide 5 + `#impact` page, real data only (KG/pickups/donations/friends), collector weight (KG) mandatory, Eco Hero certificate PDF. Backend: `database/impact.sql`.
