# KABEDWOUL — Live Website Backup

Doorstep scrap pickup platform for Srinagar, Kashmir.
**Live site:** https://kabedwoul.pages.dev
**Tagline:** Your Scrap. Our Pickup. A Cleaner Kashmir.
**Developed by:** SULTAN SYNTRIX (Founder & CEO: Ainoor Sultan)

## What's in this folder

- `website/index.html` — the complete live website (single file: Home, Book, Track, My Bookings, More, Our Team, Donation, Seller/Collector/Admin panels, AI features)
- `website/deploy_pages.py` — Cloudflare Pages deploy script (needs your own Cloudflare token via secure storage; no secrets in this repo)
- `ai/ai-model.json` — trained scrap photo-recognition model (9 categories)
- `ai/TRAINING_REPORT.md` — AI/ML training report (photo model, price estimate, matching, fake detection, chatbot, security)
- `database/*.sql` — Supabase database schema and migrations (run in order on a fresh Supabase project; admin password is redacted as `CHANGE_ME_ADMIN_PASSWORD` — set your own)
- `docs/KABEDWOUL_OWNER_GUIDE.md` — full owner handover guide (Hinglish)

## How it works

1. Seller books a pickup on the website (photo AI suggests scrap category, price estimate shown).
2. Online, Aadhaar-verified collectors get a Rapido-style offer with ringtone; first to accept wins.
3. Collector weighs scrap at the door, pays the seller, payment verified by OTP.
4. Donation pickups (Sadqa Jariya) collect used clothes/items for poor families — no payment.

## Important

- This repository is public. Never commit passwords, OTPs, API tokens, Aadhaar data, or customer data.
- The Supabase key in the website is the public anon key protected by Row Level Security — that is by design. Never publish the service-role key.
- Service is currently live in Srinagar only.
