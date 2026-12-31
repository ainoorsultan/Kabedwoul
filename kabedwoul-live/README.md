# KABEDWOUL — Doorstep Scrap Pickup Platform

> **Your Scrap. Our Pickup. A Cleaner Kashmir.**
> Live: **https://kabedwoul.pages.dev** · Service area: Srinagar, J&K (expanding later)
> Developed by **SULTAN SYNTRIX** — Founder & CEO: **Ainoor Sultan** (A Son of Kashmir)
> Co-Founder & Marketing Head: Yamin Khursheed Barta · Operations Head: Riyan Ahmad Sofi

KABEDWOUL lets households, hotels, shops and restaurants book a doorstep scrap
pickup. A verified collector arrives, weighs the scrap in front of the seller,
and pays fair money verified by OTP. Used clothes/items can also be donated
free through **Sadqa Jariya** donation pickups for poor families.

---

## Repository layout (read this first)

```
kabedwoul-live/
├── README.md                  ← you are here
├── website/
│   ├── index.html             ← THE ENTIRE LIVE WEBSITE (single file, see below)
│   └── deploy_pages.py        ← deploy script for Cloudflare Pages
├── ai/
│   ├── ai-model.json          ← trained scrap photo-recognition model (9 categories)
│   └── TRAINING_REPORT.md     ← how every AI/ML model was trained + test results
├── database/
│   ├── README.md              ← migration order + database notes
│   └── *.sql                  ← Supabase (PostgreSQL) schema & migrations
└── docs/
    ├── ARCHITECTURE.md        ← system design, flows, security model
    └── KABEDWOUL_OWNER_GUIDE.md ← full owner handover guide (Hinglish)
```

## Architecture in 30 seconds

| Layer | Technology | Notes |
|---|---|---|
| Frontend | Single HTML file (vanilla JS/CSS, PWA) | No build step. Mobile-first, installable |
| Hosting | Cloudflare Pages (free) | `kabedwoul.pages.dev`, push notifications via service worker |
| Backend / DB | Supabase PostgreSQL + RPC functions | Row Level Security on every table; frontend only calls RPCs |
| Auth | Email OTP (Brevo) | Seller, collector and payment verification; WhatsApp OTP planned |
| AI | TensorFlow.js + MobileNet embeddings in browser | Photo → scrap category; price estimate; chatbot; fake-booking score |
| Notifications | Web Push (VAPID) | Collector offer ringtone + push, admin/seller updates |

There is **no separate backend server**. All business logic lives in
PostgreSQL RPC functions (`database/*.sql`), which keeps hosting free and
the attack surface small.

## The single-file website (`website/index.html`)

Everything is in one file on purpose: zero build tooling, instant deploys,
works on low-end phones. Inside it you will find, in order:

1. `<head>` — meta, PWA manifest hooks, theme CSS (forest green / cream chinar theme)
2. Splash screen, header, bottom tab bar (Home · Book · Track · My Bookings · More)
3. Screens: Home (quote/donation/team carousel), Book Pickup form, Track,
   My Bookings, More, Our Team (`#team`), Donate (`#donate`)
4. Seller panel (OTP login), Collector panel (`#collector`), Admin panel (`#admin`, secret)
5. Booking logic, Rapido-style collector offers + ringtone, push subscription
6. AI features: photo recognition, price estimate, chatbot
7. Permission setup screen (notifications / location / camera / ringtone)

> ⚠️ The live HTML is patched directly. Do **not** regenerate it from an
> older template — features added after launch live only in this file.

## Setup from scratch (new programmer)

1. **Database:** Create a free Supabase project. Run the SQL files in the
   order listed in `database/README.md`. Set your own admin password
   (the repo copy is redacted as `CHANGE_ME_ADMIN_PASSWORD`).
2. **Email OTP:** Create a Brevo account, store its API key in Supabase
   Vault as `brevo_api_key`. Never commit the key.
3. **Website config:** In `website/index.html`, set your Supabase project
   URL and **anon (public) key**. RLS protects the data; never put the
   service-role key in frontend code.
4. **Deploy:** `python3 website/deploy_pages.py` with your own Cloudflare
   token in secure storage, or drag-and-drop the folder into Cloudflare Pages.
5. **Push notifications:** Generate VAPID keys, put the public key in the
   website and the private key only in Cloudflare Pages environment secrets.

## Main user flows

- **Seller:** Book Pickup → category/quantity (or AI photo) → address/date →
  Booking ID → collector arrives → weighing → payment OTP → paid.
- **Collector:** OTP login → Aadhaar verification (admin-approved) →
  permission setup → ONLINE → offer rings (60s) → Accept → Call Seller →
  collect → submit payment → seller OTP verifies.
- **Admin:** `#admin` + password every time → bookings, collector approval,
  Aadhaar review, assignment backup, donations, AI rates, suspicious flags.
- **Donation:** Donate form → offer to collectors → collect → team delivers
  to deserving families. No payment to donor.

## Security rules (do not break these)

- Repo is **public**: never commit passwords, OTPs, API tokens, Aadhaar
  numbers/photos, or customer data.
- Admin entry is secret (`#admin`) and asks the password every time.
- Seller phone is hidden from collectors until they accept a pickup.
- Aadhaar data lives in a locked table; only admin can view/approve.
- Bookings are never auto-cancelled if no collector accepts — admin assigns manually.

## Costs

Currently **₹0/month** (Cloudflare Pages free + Supabase free + Brevo free
300 emails/day). Paid later, only with founder approval: custom domain,
WhatsApp OTP, Play Store ($25 once), App Store ($99/year).

## License / ownership

© SULTAN SYNTRIX. All rights reserved. This code is published for
transparency and backup; reuse requires written permission from the founder.


## 31 Dec 2026 UPDATE
- AI photo recognition and AI price estimate were REMOVED from the live website for now (founder decision); `ai/ai-model.json` is kept for future use and is not served by the website. Chatbot no longer quotes rates/estimates.
- Remaining live AI/systems (4): smart collector matching, fake-booking detection, English+Hinglish chatbot, security hardening.
- My Environmental Impact dashboard added: Homepage carousel slide 5 + `#impact` page, real data only (KG/pickups/donations/friends), collector weight (KG) mandatory, Eco Hero certificate PDF. Backend: `database/impact.sql`.
