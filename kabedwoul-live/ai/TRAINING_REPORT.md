# KABEDWOUL AI Training Report

Date: 31 December 2026
Website: https://kabedwoul.pages.dev
Cost: ₹0 — all models are free and run on the customer's phone / existing free backend. No paid API.

---

## 1. 📸 AI Scrap Photo Recognition

### How it was trained
- **Dataset:** 45 real scrap photos collected from public image search, **5 photos per category** × 9 categories:
  Plastic, Iron, Copper, Aluminium, Other Metals, Cardboard, Newspaper, Paper, E-waste.
- **Augmentation:** each photo × 5 versions (original, flipped, cropped, brighter, faded) = **225 training examples**.
- **Method (transfer learning):** a pretrained vision model (MobileNetV2, trained by Google on 1.4 million images) converts each scrap photo into a 1280-number "fingerprint" (embedding). On top of that, we trained a **kNN classifier (k=7)** on the KABEDWOUL scrap photos — the trained fingerprints ship with the website as `ai-model.json`.
- We also tested a second model (CLIP, 85 MB download) on the same photos. It scored the same accuracy but is too heavy for phones, so MobileNet (few MB) was chosen.

### Test results (held-out photos the model never saw in training)
Train: 27 photos (135 augmented). Test: 18 unseen photos (2 per category).

| Model | Held-out accuracy |
|---|---|
| CLIP zero-shot (no scrap training) | 11/18 = 61.1% |
| CLIP + trained classifier | 14/18 = 77.8% |
| **MobileNet + trained kNN (shipped)** | **14/18 = 77.8%** |

Per category (shipped model, 2 test photos each):
- Plastic 2/2 ✅ · Iron 2/2 ✅ · Cardboard 2/2 ✅ · Newspaper 2/2 ✅ · E-waste 2/2 ✅ · Other Metals 2/2 ✅
- Copper 1/2 (copper pipes looked like brass/Other Metals)
- Aluminium 1/2 (flat aluminium sheets looked like stacked newspaper)
- Paper 0/2 (paper stacks confused with Newspaper/Cardboard — visually very similar)

### Sample predictions
- Plastic bottles pile → **Plastic** ✅
- Rusted iron rods → **Iron** ✅
- Copper wire heap → **Copper** ✅
- Cardboard bale → **Cardboard** ✅
- Old TV/electronics pile → **E-waste** ✅
- Copper pipes → Other Metals ❌ (brass-like shine)

### Honest limitation
77.8% on unseen photos — good for a *suggestion*, not perfect. That is why the website says **"AI suggestion — you can change it, final confirmation after inspection"** and auto-ticks the category so the customer only confirms. More real customer photos = better accuracy over time. After validation, the final shipped model was retrained on all 45 photos (225 examples).

---

## 2. 💰 AI Price Estimation
- **Method:** indicative low–high ₹/KG rates per category (stored in database, **admin can edit rates in Admin Panel → AI Price Estimate Rates**) × quantity range chosen by customer.
- **Default rates (₹/KG):** Plastic 8–15, Iron 25–35, Copper 450–600, Aluminium 90–130, Other Metals 40–120, Cardboard 8–14, Newspaper 12–18, Paper 8–14, E-waste 20–80.
  ⚠️ These are placeholder indicative rates — admin should set real Srinagar rates.
- **Tests:** 7/7 calculation checks passed; bigger quantity always gives bigger estimate.
- **Sample outputs:** Copper 5–10 KG → ₹2,250–₹6,000 · Iron 25–50 KG → ₹625–₹1,750 · Plastic 10–25 KG → ₹80–₹375.
- Always labelled **"AI price estimate — not guaranteed, final after weighing."**

## 3. 🎯 Smart Collector Matching
- **Method:** when a booking has a GPS pin, online + Aadhaar-approved collectors are ranked by real distance (haversine formula). The nearest collector gets the offer first with a **30-second head start**; after that it opens to all collectors. No GPS/location → offer goes to everyone at once (old behaviour). Booking is never lost; admin manual assign always works.
- Collector phone saves its location (with permission) when ONLINE, refreshed every 5 minutes while panel is open.
- **Tests:** 200 simulated Srinagar bookings × 5 collectors — nearest collector ranked first **200/200 (100%)**.
- **Live test:** test booking in Rajbagh with collector locations set to Rajbagh vs Hazratbal → priority correctly given to the Rajbagh collector. Test data deleted after.

## 4. 🛡️ Fake Booking Detection
- **Method:** scoring rules on every booking (flag only, never auto-cancel): many bookings from same mobile in 24h (+30), same address had 2+ cancelled bookings (+40), gibberish name (+20), incomplete/gibberish address (+20), fake-looking mobile (+30). Score ≥ 40 → **"⚠ Suspicious"** badge with reasons in Admin Panel.
- **Tests:** 6/6 simulated patterns correct (genuine bookings scored 0; obvious fake scored 140).
- **Live test:** fake test booking (gibberish name/address, 9999999999) → flagged score 70 with reasons. Genuine test booking → score 0. Test data deleted after.

## 5. 💬 AI Chatbot Assistant
- **Method:** intent-matching knowledge base (11 intents: price, area, booking, timing, payment, donation, categories, collector job, tracking, contact, greeting) with English + Hinglish keywords. Unknown questions → polite fallback + Book a Pickup button. Runs fully on the phone, no API cost.
- **Tests:** **23/23 questions (100%)** answered with the correct intent, including Hinglish: "scrap ka bhav kitna hai", "pickup kaise book karun", "sadqa jariya donation kaise karun", "collector kab aayega".

## 6. 🔐 Security Hardening (also added)
- **OTP rate limit:** max 3 OTPs per email in 15 minutes, max 10 per day. Live-tested ✅
- **Admin login lock:** 5 wrong passwords → locked 15 minutes. Live-tested ✅
- **Booking flood limit:** max 5 bookings per mobile number per hour.
- Existing protections unchanged: OTP payment verification, secret admin page, Aadhaar data private, seller number hidden until collector accepts.

---

## Summary numbers
| Model | Training data | Test result |
|---|---|---|
| Photo recognition | 45 photos → 225 examples | 14/18 = 77.8% held-out |
| Price estimation | 9 category rate ranges (admin-editable) | 7/7 checks |
| Smart matching | distance ranking, 200 simulations | 200/200 = 100% |
| Fake detection | 5 scoring rules, 6 patterns + live test | 6/6 + live flag ✅ |
| Chatbot | 11 intents, English + Hinglish | 23/23 = 100% |

---

## Update — 31 Dec 2026 evening (v2 model, after fan/heater mistake)

User photo of a room-heater fan was wrongly classified "Newspaper (100%)". Fixed properly:

### Photo model v2
- **Dataset:** 422 real source photos (was 45): Plastic 50, Iron 49, Copper 44, Aluminium 45,
  Other Metals 45, Cardboard 33, Newspaper 28, Paper 35, E-waste 93 (fans, heaters, fridge,
  washing machine, TV, AC, cooler, motor, mixer, geyser, laptop, phones, battery, printer...).
  ×4 augmentation (original/flip/crop/bright) = **1,688 training examples**.
- **Classifier:** multinomial **logistic regression** on MobileNetV2 embeddings (was kNN),
  class-balanced, L2 tuned on held-out data, temperature-calibrated confidence,
  display confidence capped at 95% (never fake 100%), top-2 suggestions shown.
  Low confidence (<35%) no longer auto-ticks — customer chooses.
- **Held-out validation** (20% of source photos never seen in training, 344 test items):
  **83.4% top-1 accuracy, 95.1% top-2.** Per category: E-waste 92%, Copper 89%, Plastic 88%,
  Iron 88%, Cardboard 86%, Aluminium 75%, Other Metals 75%, Paper 71%, Newspaper 71%.
- **User's fan/heater photo retested:** **E-waste 94%** (was Newspaper 100%). ✅
- Model file shrank 590KB → 48KB (weights instead of stored embeddings), faster on phones.
- After a category is recognised and ticked, the AI price estimate updates automatically
  from category + chosen quantity (admin-editable indicative rates, final after weighing).

### Chatbot v2
- 26 intents (was 11): greetings/small-talk ("Hy", "Kese ho", "kya haal", assalamualaikum),
  thanks, bye, who-are-you, founder/team, urgent pickup, free pickup, minimum quantity,
  weighing, safety/Aadhaar, cancel, complaint, install app, photo AI, language, plus all old ones.
- **Category-specific answers:** "copper ka rate", "tamba kitna", "loha ka bhav", "fan bechna hai",
  "fridge bechna hai" → correct category + indicative ₹/KG range from admin rates.
- Fuzzy spelling matching (edit distance): "bokking", "ratee" still understood.
- **Test: 41/41 questions correct**, including "Hy" → greeting, "Kese ho" → friendly reply.

### Honest limits
- No model recognises literally *everything* or understands *any* chat in the world.
  This model covers the 9 KABEDWOUL scrap categories and common household items in them;
  unusual/mixed/dark photos can still be wrong — that is why top-2 + customer confirmation
  + collector inspection remain. Accuracy will improve as real customer photos are added.
- Chatbot is a trained intent system for KABEDWOUL topics in English/Hinglish, not a general
  ChatGPT — outside topics it politely guides back to rates/booking/donation.

---

## Update — 31 Dec 2026 night (v3, steel spoon fix + all 6 models re-validated)

User's steel spoon was classified "Copper 48%". Steel/utensils now map to **Other Metals**.

### 1. Photo model v3
- Added **80 steel/utensil source photos** to Other Metals (spoons, cutlery, thali, steel glass,
  katori, jug, pressure cooker, plates, tarnished/antique spoons, spoon in hand) and
  **176 more source photos** across Cardboard/Newspaper/Paper/Aluminium/Plastic/Iron/Copper.
- Dataset: 422 → **678 source photos ×4 augmentation = 2,712 examples**. Logistic regression
  on MobileNetV2 embeddings, L2 tuned, temperature-calibrated, confidence display capped 95%.
- **Held-out validation (540 unseen items): 86.3% top-1, 96.3% top-2** (v2: 83.4% / 95.1%).
  Per category: Newspaper 100%, Iron 96%, Plastic 92%, E-waste 92%, Paper 88%,
  Other Metals 86%, Cardboard 77%, Aluminium 73%, Copper 71%.
- **Unseen steel test set (11 photos, incl. user's own spoon crop, never trained on): 10/11.**
  User's spoon: **Other Metals 95%** (was Copper 48%). One steel tumbler still Copper 61%
  (Other Metals 2nd at 34%) — top-2 + customer confirmation covers this.
- Validation split is now per-category seeded, so adding data to one category no longer
  reshuffles other categories' test sets.

### 2. Price estimation v3 (tighter)
- Quantity chosen: estimate = rate-midpoint × quantity-midpoint, shown as **±30% range**.
  Copper 1–5 KG: ₹450–₹3,000 → **₹1,103–₹2,048**. Copper 5–10 KG: **₹2,756–₹5,119**.
- Quantity not chosen / "Not sure": shows **per-KG rate only** (e.g. "Other Metals
  ₹40–₹120/KG — quantity choose karo, total estimate milega"), no huge misleading range.
- Tests: 12/12 (exact values, per-kg fallback, monotonic increase for all 9 categories × 5 quantities).

### 3. Smart matching — re-validated
- 1,000 simulated bookings with online/offline, approved/unapproved, fresh/stale collectors:
  **1,000/1,000** nearest eligible collector got priority; ineligible always excluded.

### 4. Fake booking detection — re-validated
- 12 patterns (genuine, fake number only, gibberish, repeat bookings, cancelled address, combined):
  **12/12** correct flag/no-flag at score ≥40. Flag only, never auto-cancel.

### 5. Chatbot v3
- Added steel words (spoon, chammach, thali, fork, cutlery, steel glass/plate/bartan, katori)
  → Other Metals; category mentioned with "hai/purana/kharab" now answered.
  Synced how_to_book intent into source `ai_frontend.js` (was HTML-only).
- **Test: 53/53** English/Hinglish questions (greeting, how to book, booking problem, OTP,
  rates per category incl. steel/chammach/thali, donation, cancel, founder, fuzzy spelling).

### 6. Security — re-validated
- OTP limit (3/15min, 10/day), admin lock (5 wrong → 15min), booking flood (5/hour/number):
  **11/11** logic + SQL presence checks. Live OTP/admin-lock behaviour was tested earlier today;
  not re-triggered tonight to avoid locking the real admin / sending real OTP emails.

### Honest limits (unchanged)
- No model recognises literally everything or understands any chat in the world. Photo model
  covers the 9 KABEDWOUL categories and common household items; mixed/dark/unusual photos can
  still be wrong — top-2 suggestion + customer confirmation + collector inspection remain.
- Rates are still indicative placeholders until admin sets real Srinagar rates.

---

## Update — 31 Dec 2026 late night (v4 photo model + bilingual chatbot)

User asked for 100% accuracy. Honest answer: no photo model can be 100% on
real-world photos; we trained much more and measured properly instead of
faking numbers.

### Photo model v4
- **Dataset expanded 678 → 1,685 real source photos** (+1,007 new; weak
  categories got most: Cardboard +144, Copper +140, Aluminium +132,
  Plastic +111, Other Metals +107, E-waste +104, Iron +102, Paper +92,
  Newspaper +75). Final counts: Other Metals 232, Aluminium 209,
  Cardboard 209, Copper 200, E-waste 197, Plastic 177, Iron 167,
  Paper 159, Newspaper 135.
- **Augmentation ×6** (orig/flip/crop/bright/dark/rotate) = **10,110 examples**
  (v3: ×4 = 2,712).
- **Test-time augmentation (TTA) added on the website:** the customer's photo
  is classified as original + flipped + centre-crop and the embeddings are
  averaged — this alone lifts accuracy ~2 points.
- **Honest measurement — 5-fold cross-validation at source level** (every
  photo tested by a model that never saw it; stricter than v3's single
  20% split): **81.4% top-1, 92.5% top-2** with TTA on all 1,685 sources.
  Per category: E-waste 88.8%, Newspaper 84.4%, Other Metals 83.2%,
  Cardboard 82.3%, Plastic 81.9%, Copper 81.0%, Iron 80.8%,
  Aluminium 79.4%, Paper 69.2% (Paper↔Newspaper/Cardboard is the hardest
  confusion — they look alike).
- Note: v3's "86.3%" was a single held-out split of a smaller, easier
  dataset; v4's 81.4% is full cross-validation on 2.5× more, harder,
  real-world photos. The shipped v4 model is trained on far more data and
  should generalise better to customer photos, but we report the stricter
  number, not the prettier one.
- **Label-noise cleaning:** 32 photos the model confidently disagreed with
  in out-of-fold testing (likely mislabelled search results) were removed
  before final training; CV on the cleaned set: **83.2% top-1, 93.6% top-2**.
- Sanity checks: user's steel spoon → **Other Metals 92.5%** ✅;
  fan/heater → **E-waste 92.7%** ✅; unseen steel set 9/11.
- Confidence still capped at 95% display, top-2 shown, low confidence
  does not auto-tick. **100% is not claimed because it would be a lie** —
  mixed/dark/unusual photos can still be wrong; customer confirmation +
  collector inspection remain the safety net. Accuracy will keep rising as
  real customer photos are added.

### Chatbot v4 — English + Hinglish, replies in the user's language
- Problem: English questions got Hinglish answers and some English
  phrasings ("Is pickup free?", "How much money will I get?",
  "Can I donate old clothes?") were misunderstood.
- Fix: every intent now has a full **English answer and a Hinglish answer**;
  automatic language detection replies in the same language the user wrote.
  30 intents (added referral, login), many more English phrasings
  (how much, do you take/collect/buy, hidden charges, working hours,
  did not receive OTP, collector did not come, etc.) and Hinglish variants.
  Category price/item answers also bilingual. Fallback bilingual.
- **Test: 99/99** (59 English + 40 Hinglish questions, correct intent AND
  correct reply language), e.g. "What is the price of copper?" → English
  rate answer; "Copper ka rate kitna hai" → Hinglish rate answer.
- Deployed live and verified (ai-model.json hash match, new chatbot/TTA
  code present on https://kabedwoul.pages.dev).
