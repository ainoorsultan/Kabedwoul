# KABEDWOUL — Owner Guide (Full Handover File)

**Founder ke liye complete guide — Hinglish mein, simple shabdon mein samjhaya hua**

- **Company:** KABEDWOUL — doorstep scrap pickup, Srinagar
- **Tagline:** Your Scrap. Our Pickup. A Cleaner Kashmir.
- **Developed by:** SULTAN SYNTRIX
- **Founder & CEO:** Ainoor Sultan (A Son of Kashmir)
- **Website (sirf yehi public link hai):** https://kabedwoul.pages.dev
- **Guide banayi gayi:** 31 December 2026

> **Sabse zaroori baat:** Ye file tumhari company ka poora map hai. Isme koi password, OTP ya secret key nahi likhi hai — woh kabhi kisi file, chat ya screenshot mein mat rakho. Passwords sirf tumhare dimaag mein aur tumhare accounts mein rehne chahiye.

---

## 1. KABEDWOUL kya hai — ek nazar mein

KABEDWOUL ek web app hai jisme Srinagar ke log ghar baithe scrap (kabadi ka samaan) bech sakte hain:

1. Customer website par **Book a Pickup** dabata hai, form bharta hai.
2. Booking saare **online + Aadhaar-verified collectors** ko jaati hai (Rapido style offer, ringtone ke saath).
3. Jo collector pehle **Accept** karta hai, usko customer ka number milta hai.
4. Collector ghar aata hai, scrap tolta hai, paisa deta hai.
5. Payment **OTP se verify** hota hai — customer ke phone/email par OTP aata hai, woh batata hai, tab payment confirm hota hai.
6. Admin (tum) sab kuch Admin Panel mein dekh sakte ho — bookings, collectors, paisa, munafa.

Saath mein **Donation Pickup (Sadqa Jariya)** bhi hai — purane kapde, joote, khilone wagera gareeb parivaron ke liye free mein collect hote hain, isme koi payment nahi hota.

**Service abhi sirf Srinagar mein live hai.** Aage Kashmir/Jammu expansion ka plan hai.

### Scrap categories (9)
Plastic, Iron, Copper, Aluminium, Other Metals, Cardboard, Newspaper, Paper, E-waste.
**Note:** Kapde/joote scrap mein nahi aate — woh sirf Donation mein aate hain.

---

## 2. Team

| Naam | Role |
|---|---|
| **Ainoor Sultan** | Founder & CEO, KABEDWOUL · Founder & CEO, SULTAN SYNTRIX · First-year BTech, Artificial Intelligence & Data Science |
| **Yamin Khursheed Barta** | Co-Founder & Marketing Head — BCA (AI & ML), NIELIT Srinagar |
| **Riyan Ahmad Sofi** | Operations Head — ground operations, collection, coordination |

Team page website par hai: **https://kabedwoul.pages.dev/#team** (More tab mein sabse pehle "Meet Our Team" bhi hai).

Visiting card par numbers: Mr. Ainoor [phone redacted], Mr. Yamin [phone redacted], Mr. Reyan [phone redacted]. Card ki file: `workspace/your_files/kabedwoul-visiting-card/` (PDF + front/back PNG). Print karwana ho toh: front-back, 300 GSM matte.

---

## 3. Website — kabedwoul.pages.dev

### Public link
- **Sirf yehi link share karna hai: https://kabedwoul.pages.dev**
- Purana link (jisme tumhara naam tha) band kar diya gaya hai — woh dobara kabhi live mat karna.
- Ek aur free link banaya tha jo tumne reject kar diya tha — woh bhi kabhi share mat karna.
- Apna domain (kabedwoul.in / .com) abhi nahi liya hai kyunki paisa nahi tha. Jab budget ho: .in takreeban ₹550–900/saal + GST, .com takreeban ₹1,300/saal + GST.

### Website ke hisse (tabs)
- **Home** — quote carousel (Sheikh-ul-Alam RA, Amir Khusrau RA, Sadqa Jariya donation slide, Meet Our Team slide), bada Book a Pickup button, donation section.
- **Book** — pickup booking form. Photo AI, category tick, quantity, price estimate, address, GPS pin (optional), date/slot.
- **Track** — Booking ID se status dekhna, animated timeline, collector ka naam.
- **My Bookings** — Seller login (email OTP), apni bookings, payment OTP, Eco Hero referral.
- **More** — Meet Our Team (sabse pehle), How It Works, categories, trust, FAQ.
- **Donation page** — kabedwoul.pages.dev/#donate
- **Team page** — kabedwoul.pages.dev/#team

### App jaisi feeling (PWA)
Website phone ke Home Screen par app ki tarah add ho sakti hai:
- **Android:** Chrome mein kholo → Install banner / menu → Install app.
- **iPhone:** Safari mein kholo → Share button → Add to Home Screen → icon se kholo.
- iPhone par notifications aur ringtone ke liye Home Screen icon se kholna zaroori hai.

### Website ki bhasha
Website aur OTP emails **poori English** mein hain (customer ke liye). Chat mein hum Hinglish bolte hain, lekin customer ko dikhne wali har cheez English hai — ye rule hamesha rakho.

---

## 4. Admin Panel — tumhara control room

### Kaise kholein
1. Browser mein kholo: **https://kabedwoul.pages.dev/#admin**
2. Ya website ke footer mein chhota sa dot hai, uspar tap karo.
3. **Admin password daalo** — password tumhe pata hai, is file mein nahi likha. Har baar password mangega, phone mein save nahi hota. Ye jaan-bujh kar aisa hai taaki koi aur tumhara phone uthakar admin na khol sake.
4. Admin page ka koi public link/button website par nahi hai — customer ko kabhi mat batao ki admin page kahan hai.

### Admin Panel mein kya-kya hai
- **Saari bookings** — status, customer, address, category, quantity.
- **Waiting bookings banner** — "⏳ X bookings waiting for a collector" — jo booking koi collector accept na kare, woh yahan dikhegi. Booking kabhi khud cancel nahi hoti; tum manually collector assign kar sakte ho.
- **Collector assign karna** — sirf Aadhaar-approved collector ko hi assign hoga. Unverified collector dropdown mein disabled dikhega.
- **Collectors banana** — naya collector ID banana (naam, mobile, email).
- **Aadhaar verification** — collector ne Aadhaar number + photo bheja ho toh "View Aadhaar" → check karke **Approve / Reject**. Approve hue bina collector ko koi pickup nahi milega.
- **Donation pickups** — donation bookings, status (Received → Pickup Scheduled → Collected → Delivered), donor ko call, collector assign.
- **Paisa hisaab** — resale (scrap aage bechne ki kamai), expenses (kharcha), profit = resale − purchase cost − expenses.
- **AI Price Estimate Rates** — category ke per-kg rates yahan se badlo. Abhi andaze wale rates lage hain; jab asli Srinagar market rates pata chalein, yahan set kar do.
- **Suspicious bookings** — fake lagne wali booking par "⚠ Suspicious" badge reason ke saath (AI fake detection). Auto-cancel kabhi nahi hota, faisla tumhara.

### Admin safety
- 5 baar galat password = 15 minute lock (brute-force rokne ke liye).
- Admin password kisi ko mat do — na collector ko, na dost ko, na screenshot mein bhejo.
- Password badalna ho toh developer/Muse se kaho, ya Supabase se reset hota hai (Section 7).

---

## 5. Collector Panel — collector ka kaam

### Kaise kholein
- Website ke upar right corner mein chhota sa **Collector** button hai, ya link: **https://kabedwoul.pages.dev/#collector**
- Collector apne email par OTP se login karta hai. Login 90 din tak yaad rehta hai (baar-baar OTP nahi mangega).

### Collector ko pehle ye karna hai (permission setup)
Login ke baad permission screen aati hai. Collector ko ye sab Allow karna hai:
1. **🔔 Notifications — Allow** (pickup ki khabar ke liye)
2. **📍 Location — Allow** (paas wali booking pehle milne ke liye)
3. **📷 Camera — Allow** (Aadhaar photo ke liye)
4. **🔊 Pickup ringtone — Allow sound** (ringtone bajne ke liye)
5. **📞 Phone calling** — ready rehta hai, permission nahi chahiye.

Jab tak notifications + ringtone allow na ho, collector aage nahi badh sakta. **iPhone collector** ko pehle site Home Screen par add karni hogi, phir icon se kholkar Allow karna hoga — panel mein step-by-step guide card khud dikhta hai.

### Roz ka kaam
- Panel ke upar beech mein chhota **ONLINE / OFFLINE** pill button hai (Rapido style). ONLINE = booking milegi, OFFLINE = nahi milegi.
- Nayi booking aane par poori screen par **offer box** khulta hai, **"कबर्ड वॉल पिकअप!"** ringtone lagatar 60 second bajti hai, vibration bhi hota hai.
- **Accept** dabane par booking us collector ki ho jati hai, phir **📞 Call Seller** button number ke saath dikhta hai. Accept se pehle customer ka number nahi dikhta (privacy).
- **Decline** dabane par sirf us collector ke liye booking chhup jati hai, dusron ko dikhti rehti hai.
- Jo pehle Accept kare, booking uski. Dusron ko "Already taken" dikhega.
- Donation pickup bhi isi tarah aata hai, uspar saaf likha hota hai "🤲 DONATION Pickup — Sadqa Jariya, no payment".
- Pickup ke baad collector payment amount daalta hai, customer ko OTP jata hai, customer OTP batata hai, collector OTP daalkar payment verify karta hai.

### Aadhaar rule (pakka rule)
- Collector ko Aadhaar number + photo submit karna hai.
- Tum Admin Panel se Approve karoge tabhi woh pickup le sakta hai.
- Bina approval ke na offer milega, na tum assign kar sakoge.
- Aadhaar number/photo sirf tum (admin) dekh sakte ho. Customer ya public ko kabhi nahi dikhta. List mein number chhupa hota hai (XXXX-XXXX-1234).

### Abhi ke verified collectors
Database saaf karne ke baad (31 Dec 2026) sirf **2 Aadhaar-verified collectors** hain: **Reyan** aur **Yamin**. Baaki demo data delete ho chuka hai — ab jo booking aayegi woh asli hogi.

---

## 6. Seller (Customer) side

- Customer bina login kiye booking kar sakta hai. Booking par **Booking ID** aur **Customer ID** milta hai, email par receipt bhi jata hai.
- **My Bookings** mein email OTP se login karke apni bookings, payment OTP aur Eco Hero referral dekh sakta hai.
- **Eco Hero referral:** Har customer ka apna referral code hai. 5 doston ko bulane par naam wala certificate (PNG) milta hai. Isme koi paisa kharch nahi hota — ye tumhara faisla tha, cash reward nahi hai.
- Ek hi email/mobile se seller ID bhi ban sakti hai aur collector ID bhi — dono alag-alag rehte hain (dual role ON hai).
- Seller login bhi 90 din yaad rehta hai.

---

## 7. Accounts — sab access kahan hai

> Saare accounts **tumhare email** par hain. Muse/developer ke paas tumhara password nahi hai aur hona bhi nahi chahiye. Login hamesha official website se karo, kisi ke bheje link se nahi.

### 7.1 Cloudflare (website yahan live hai)
- **Kaam:** Website hosting (kabedwoul.pages.dev), bilkul free plan.
- **Login:** https://dash.cloudflare.com — email **ainoorsultan11@gmail.com**
- **Project ka naam:** `kabedwoul` (Pages project)
- **Capacity:** Free plan mein takreeban 1 lakh requests roz — shuruaat ke liye bohat hai.
- **Website update (deploy) kaise hoti hai:** Developer computer se ek command chalti hai:
  `python3 ~/workspace/kabedwoul-supabase/deploy_pages.py`
  Ye website ki file, logo, app manifest aur notification wala hissa Cloudflare par upload kar deta hai. Deploy ke baad kabhi-kabhi 1–2 minute "522 error" aata hai — ye normal hai, refresh karne se theek ho jata hai.
- **Dhyan do:** Ek saath bohat saare deploy karne par Cloudflare kuch der ke liye rok deta hai (rate limit / 429 error). Thodi der ruk kar dobara try karo, ghabrana mat.
- **Purana worker kabhi deploy mat karna** — purana naam-wala link band rakho.

### 7.2 Supabase (database — saara data yahan hai)
- **Kaam:** Bookings, customers, collectors, payments, Aadhaar, donations — sab data yahan band (secure) rakha hai.
- **Login:** https://supabase.com/dashboard — tumhare account se.
- **Project:** KABEDWOUL, Free plan, Singapore region.
- **Project ref:** `gogulgiceihmansekotg`
- **Project URL:** https://gogulgiceihmansekotg.supabase.co
- **Database password:** Tumne setup ke time banaya tha. Woh kisi ko mat batao, chat mein kabhi mat bhejo. Bhool jao toh Supabase dashboard se reset hota hai.
- **Tables (data ki almariyan):** profiles (seller/collector), bookings, booking items, payments, donations, collector Aadhaar, login OTPs, sessions, push subscriptions, app settings (rates wagera), inventory/resale/expenses.
- **Security:** Database bahar se seedha nahi khulta. Website sirf tay-shuda functions (RPC) se baat karti hai. Aadhaar wali table poori band hai — sirf admin function se khulti hai.
- **SQL files kahan hain:** `workspace/kabedwoul-supabase/` folder mein har feature ki .sql file hai (schema.sql, rpc.sql, panels.sql, aadhaar.sql, collector-offers.sql, donations.sql, persistent-login.sql, ai-ml.sql wagera). Naya feature lagana ho toh nayi SQL file Supabase dashboard ke SQL Editor mein chalti hai.
- **Ek zaroori baat:** Jo access token Muse ko diya gaya tha, usse naya Supabase project nahi ban sakta (permission nahi hai). Isiliye MY MANZIMYOR ka alag database abhi pending hai — woh tumhe khud dashboard se free project banakar dena hoga jab chaho.

### 7.3 Brevo (OTP emails yahan se jate hain)
- **Kaam:** Login OTP, payment OTP aur booking receipt emails bhejna.
- **Login:** https://app.brevo.com — tumhare account se.
- **Sender email:** ainoorsultan11@gmail.com
- **Free limit:** 300 emails roz. Ye sabse pehli limit hai jo bharegi — takreeban 100–150 bookings roz par OTP emails khatam ho sakte hain. Tab paid plan ya WhatsApp OTP sochna hoga.
- **OTP system:** 6-digit OTP, login OTP 10 minute valid, payment OTP 15 minute valid. Ek email par 15 minute mein max 3 OTP, din mein max 10 (spam rokne ke liye).

### 7.4 Instagram
- **KABEDWOUL account:** @kabedwoul — yahi business account hai, yahin KABEDWOUL ki posts/reels jayengi.
- **Echoes of Imaan:** @echoes_of_imaan_13 — ye alag Islamic channel hai. **KABEDWOUL ki post ispar kabhi mat daalo, aur Echoes ki post KABEDWOUL par nahi.** Dono alag rakho.
- Brand ambassador **Shizu** ki ad reels bani hui hain (realistic lip-sync). Purani reels ke end card/caption mein purana band link hai — post karne se pehle link kabedwoul.pages.dev kar lena.

### 7.5 Email accounts
- ainoorsultan11@gmail.com — main business email (Cloudflare, Brevo sender).
- Dusra email jo tumne bataya tha woh personal rakho, business kaam main email se hi karo taaki sab ek jagah mile.

### 7.6 WhatsApp
- Tumhara personal number visiting card par hai. **Company ka alag WhatsApp number abhi nahi hai** — isiliye website par WhatsApp support button nahi lagaya. Jab company number lo, toh:
  - WhatsApp OTP shuru ho sakta hai (takreeban ₹0.115 per OTP, Meta approval 1–2 din).
  - Website par WhatsApp chat button lag sakta hai.
- **WhatsApp OTP abhi ON nahi hai** — abhi email OTP chalta hai kyunki budget nahi hai. Ye tumhara faisla tha.

---

## 8. AI Models — kya-kya laga hai

Saare AI features **free** hain, koi paid API nahi hai. Training report yahan hai: `workspace/kabedwoul-ai/TRAINING_REPORT.md`

### 8.1 Photo pehchan (AI Scrap Recognition)
- Book form mein **"📸 Upload scrap photo"** — customer scrap ki photo daale, AI category suggest karke khud tick kar deta hai, confidence % ke saath.
- Model scrap ki **422 real photos** par trained hai (1,688 examples), fan/heater/fridge/TV jaisi cheezein E-waste pehchanta hai.
- Test accuracy takreeban **83%** (top-2 suggestion mein 95%). Paper/Newspaper/Cardboard dikhne mein milte-julte hain, wahan galti ho sakti hai.
- Isiliye likha aata hai: *"AI suggestion only — final confirmation after inspection."* Customer category badal sakta hai, collector ghar par final check karta hai.
- Pehli baar photo daalne par model load hone mein 20–40 second lag sakte hain (internet chahiye). Dusri baar fast hota hai.
- Model file: `workspace/kabedwoul-supabase/ai-model.json` (website ke saath live jati hai).

### 8.2 Price estimate
- Category + quantity select karte hi andaze ka price range dikhta hai.
- Saaf likha hota hai: *"not guaranteed, final after weighing"* — customer ko jhoothi ummeed nahi milti.
- Rates Admin Panel → **"🤖 AI Price Estimate Rates"** se badlo. **Abhi andaze wale rates hain** — asli Srinagar rates pata chalte hi set kar do, estimate sahi ho jayega.

### 8.3 Smart collector matching
- GPS pin wali booking sabse paas wale online verified collector ko pehle jaati hai (30 second head start), phir sabko.
- Location na ho toh booking sabko ek saath jaati hai (purana system).
- Booking kabhi kho nahi sakti — koi accept na kare toh pending rehti hai, tum admin se manually assign kar sakte ho.

### 8.4 Fake booking detection
- Har booking par score banta hai: ek hi number se bohat bookings, ek hi address par cancels, ajeeb naam/address, fake number.
- Score zyada ho toh Admin Panel mein **"⚠ Suspicious"** badge reason ke saath. Booking auto-cancel nahi hoti.

### 8.5 AI Chatbot
- Website par neeche gol **💬 button** — "KABEDWOUL AI Assistant".
- English + Hinglish dono samajhta hai: rates, booking, area, timing, payment, donation, collector job, salaam-dua, "kese ho" wagera.
- Splash/loading page par chatbot nahi dikhta, sirf main interface par dikhta hai.
- Sach baat: ye chatbot tay-shuda sawalon ke jawab deta hai, duniya ki har baat nahi samajh sakta. Jo na samjhe, woh customer ko Book a Pickup ki taraf bhej deta hai.

### 8.6 Security (6th system)
- OTP limit (15 min mein 3, din mein 10), admin lock (5 galat password = 15 min lock), booking flood rok (ek number se ghante mein max 5 bookings).
- Database band, passwords/OTP encrypted, website HTTPS par.
- **Live collector tracking abhi nahi lagaya** — tumne kaha tha "abhi nahi, agla". Jab bolo ge tab lagega.

---

## 9. Saare features ki list (jo live hai)

**Customer ke liye:**
- Book a Pickup form (9 categories, quantity, address, GPS pin, date/slot, referral code)
- Photo AI category suggestion + price estimate
- Booking ID + Customer ID + email receipt
- Track booking (animated timeline, collector ka naam)
- Booking cancel
- My Bookings (email OTP login, payment OTP dekhna)
- Eco Hero referral + 5 doston par certificate
- Donation Pickup booking (Sadqa Jariya)
- AI chatbot (English + Hinglish)
- Install App banner (Android + iPhone, jab tak install na ho dikhta rehta hai)
- Meet Our Team page, quotes, FAQ, Why Trust section

**Collector ke liye:**
- Email OTP login (90 din yaad), permission setup screen
- Aadhaar submit + verified badge
- ONLINE/OFFLINE pill, Rapido-style offer box, 60-second ringtone ("कबर्ड वॉल पिकअप!"), vibration
- Accept/Decline, Call Seller button, My Pickups
- Donation pickups + Call Donor + Mark Collected
- Payment amount + OTP verify
- Push notifications (booking aane par, har 3 minute reminder pehle 60 minute tak)
- Maps Navigate (customer ke address tak rasta)

**Admin (tumhare) liye:**
- Saari bookings/donations, waiting banner, manual assign
- Collector banana, Aadhaar approve/reject
- Resale, expenses, profit hisaab
- AI rates badalna, suspicious booking badge
- Secret entry (#admin), har baar password

**Design:** Premium chinar theme — cream, forest green, amber. Playfair headings, girte hue chinar patte, glassy cards, har button modern premium (gradient + press effect).

---

## 10. Files aur folders ka map (workspace)

Ye saari files Muse ke workspace mein hain. Jab bhi kaam karwana ho, ye naam bata dena kaafi hai.

| Folder / File | Kya hai |
|---|---|
| `workspace/your_files/kabedwoul-website/kabedwoul-website.html` | **Website ki asli file** — saare naye features isi mein patch hue hain |
| `workspace/kabedwoul-supabase/` | Backend ki saari SQL files, deploy script, logo, founder photo |
| `workspace/kabedwoul-supabase/deploy_pages.py` | Website live karne ki command wali file |
| `workspace/kabedwoul-supabase/kabedwoul-logo.jpg` | Asli KABEDWOUL logo (har jagah yehi use hota hai) |
| `workspace/kabedwoul-supabase/ai-model.json` | Trained photo AI model |
| `workspace/kabedwoul-ai/TRAINING_REPORT.md` | AI training report (kitni photos, kitni accuracy) |
| `workspace/kabedwoul-mission-yuva/APPLICATION_DRAFT.md` | Mission YUVA application ka draft |
| `workspace/your_files/kabedwoul-project-report/` | Mission YUVA project report PDF (5 page) |
| `workspace/your_files/kabedwoul-visiting-card/` | Visiting card PDF + front/back photo |
| `workspace/your_files/kabedwoul-owner-guide/` | **Ye guide** (PDF + markdown) |
| `workspace/kabedwoul-ringtone/` | Ringtone audio files (male voice "कबर्ड वॉल पिकअप!") |
| `workspace/kabedwoul-pronunciation/` | Pronunciation samples + ad script + corrections |
| `workspace/kabedwoul-shizu/`, `workspace/kabedwoul-reel/` | Shizu ad reels + caption |
| `workspace/my-manzimyor/` | MY MANZIMYOR matrimonial site (alag project, backend pending) |

### ⚠️ Website update ki sabse zaroori warning
Website ke naye features (Aadhaar, offers, donation, ringtone, team page, AI) **seedha exported HTML file mein patch** hue hain, purane artifact source mein nahi.
**Agar koi purane artifact se dobara export kar de, toh ye saare features udd jayenge.**
Isiliye: website mein koi bhi change ho, woh `kabedwoul-website.html` file mein hi patch hoga, phir deploy hoga, phir phone par cache saaf karke check hoga. Ye baat har developer ko pehle din bata dena.

---

## 11. Website update kaise hoti hai (step by step)

1. Change `workspace/your_files/kabedwoul-website/kabedwoul-website.html` mein hota hai.
2. Agar database ka kaam hai, toh nayi `.sql` file Supabase dashboard → SQL Editor mein chalti hai.
3. Deploy command chalti hai: `python3 ~/workspace/kabedwoul-supabase/deploy_pages.py`
4. Deploy ke baad live site check hoti hai (kabedwoul.pages.dev khul raha hai, naya feature dikh raha hai).
5. Phone par purana version dikhe toh app poori tarah band karke dobara kholo — cache ki wajah se purana page atka rehta hai.
6. Ek saath bohat deploy mat karo — Cloudflare rate limit laga deta hai, thodi der rukna padta hai.

**Tumhe khud code chhune ki zaroorat nahi hai.** Muse ya koi developer ye karega. Tumhara kaam sirf ye hai: change batao, live hone par phone par test karo, galti dikhe toh screenshot bhejo.

---

## 12. Backup — data ki hifazat

- **Database backup:** 31 Dec 2026 ko data saaf karne se pehle backup liya gaya tha: `workspace/kabedwoul-supabase/backup-before-clean-2026-12-31.json`
- **Roz ka automatic backup abhi setup nahi hai** — ye karwana chahiye jab bookings badhne lagein. Supabase free plan mein limited backup hota hai; paid plan mein roz ka backup milta hai.
- **Website file ka backup:** `kabedwoul-website.html` ki ek copy apne paas (Google Drive / pen drive) rakh lo. Ye ek file hi poori website hai.
- **Ye guide** bhi apne phone/Drive mein save kar lo.
- Kuch bhi delete karne se pehle backup lena — ye rule hamesha rakho. Demo data delete karte time bhi pehle backup liya gaya tha.

---

## 13. Security rules — ye kabhi mat todo

1. **OTP kisi ko mat batao** — chahe koi bhi mange, chahe woh khud ko company/bank ka aadmi bole. Asli company kabhi OTP nahi mangti.
2. **Password chat/screenshot mein kabhi mat bhejo** — na admin password, na email password, na Supabase/Cloudflare password.
3. **Aadhaar/PAN number chat mein mat bhejo** — sirf official website par daalo.
4. **Admin password sirf tumhare paas** — collector ko bhi nahi.
5. **Accounts par 2-step verification ON rakho** — Gmail, Cloudflare, Supabase, Instagram sab par.
6. **Kisi ke bheje link se login mat karo** — hamesha khud website ka naam type karke jao (cloudflare.com, supabase.com, brevo.com).
7. **Token/key kahin dikh jaye toh turant badlo** — ek baar Supabase token screenshot mein aa gaya tha, humne turant revoke karke naya banaya tha. Wahi sahi tareeka hai.
8. **Customer ka data (number, address, Aadhaar) kisi ko mat do** — ye tumhari zimmedari hai, isse bharosa banta hai.
9. **"Paise do, account theek kar dunga"** wale message fraud hote hain. Koi bhi scheme/apply karne ke paise mange toh pehle mujhse poochho.

---

## 14. Kharcha — abhi free, aage kya lagega

### Abhi (31 Dec 2026) — ₹0 mahina
- Cloudflare Pages: Free
- Supabase: Free
- Brevo: Free (300 emails roz)
- AI models: Free (phone/browser mein chalte hain)
- Domain: nahi liya (pages.dev free link chal raha hai)

### Aage jab budget ho (tumhari marzi se hi)
| Cheez | Andaza kharcha | Kab lena hai |
|---|---|---|
| Apna domain kabedwoul.in | ₹550–900/saal + GST | Jab brand bada ho |
| WhatsApp OTP | ~₹0.115 per OTP | Jab email OTP se log pareshan hon |
| Play Store app | $25 ek baar | Jab bookings regular aane lagein |
| App Store (iPhone) | $99/saal | Jab company established ho |
| Brevo paid / zyada emails | Plan ke hisaab se | Jab 300 emails roz kam padne lagein |
| Supabase paid (backup + zyada data) | Plan ke hisaab se | Jab data/bookings bohat badh jayein |
| Trademark (KABEDWOUL naam) | ~₹4,500 | Jab naam protect karna ho |

**Rule:** Koi bhi paid cheez tumhari marzi aur budget dekhe bina shuru nahi hogi. Pehle hamesha free rasta.

---

## 15. Mission YUVA — ₹6 lakh support ka mauka

- **Kya hai:** Greenovator Incubation Foundation (GIF), NIT Srinagar — Mission YUVA Neo Innovative Enterprises, Innovation & Sustainability Challenge.
- **Support:** Initial support **₹6 lakh**, saath mein incubation + mentorship.
- **Last date: 10 January 2027** — ye date miss mat karna.
- **Kaise apply karein:**
  1. Mission YUVA portal par online apply karo: **missionyuva.jk.gov.in** (helpline: 1800-180-4969)
  2. Preferred Incubation Centre mein **Greenovator Incubation Foundation (GIF), NIT Srinagar** select karo.
  3. Application ki copy email karo GIF ko (poster par email diya hai — bhejne se pehle poster se exact email dobara check kar lena).
- **Taiyaar hai:** Application draft (`workspace/kabedwoul-mission-yuva/APPLICATION_DRAFT.md`) aur 5-page project report PDF (`workspace/your_files/kabedwoul-project-report/`).
- **Status:** Portal par signup/login ho chuka hai ("Welcome Applicant, Ainoor Sultan"). **Form submit hona abhi confirm nahi hai** — ye sabse zaroori pending kaam hai.
- **₹6 lakh ka andaza plan (report mein):** Vehicle ₹2.2L, Godown ₹1.2L, Collector kits ₹90k, Marketing ₹80k, Registration ₹50k, WhatsApp OTP + Play Store ₹40k. Ye rakam tum badal sakte ho.
- **Dhyan do:** Select hone par company registration (Pvt Ltd/LLP) karwana pad sakta hai. Apply karne ki **koi fees nahi hai** — koi paise mange toh fraud hai.

### Company registration ka plan (jab shuru karo)
1. **Partnership Firm** pehle (deed stamp paper par, ~₹2,000–5,000) — profit aur kaam ka bantwara pehle din likh kar tay karo.
2. Firm ka **PAN** banao.
3. **Udyam (MSME) registration** — bilkul free, sirf udyamregistration.gov.in par. Paise mangne wali site fake hai.
4. Bank mein **current account** kholo.
5. GST tab jab turnover ₹40 lakh cross kare (hotel/factory billing ke liye pehle bhi kaam aa sakta hai).
6. Mission YUVA select kare toh LLP/Pvt Ltd mein convert karna hoga.

---

## 16. Kuch kharab ho jaye toh kya karein

| Problem | Pehle ye karo |
|---|---|
| Website nahi khul rahi | 2 minute ruk kar refresh karo. Deploy ke turant baad 522 error normal hai. Phir bhi na khule toh Cloudflare dashboard mein project `kabedwoul` check karo. |
| Phone par purana version dikh raha hai | App poori tarah band karke dobara kholo. Cache purana page rokta hai. |
| OTP email nahi aa raha | Spam folder check karo. Brevo dashboard mein dekho 300 emails ki limit toh khatam nahi hui. Ek email par OTP limit bhi hai (15 min mein 3). |
| Collector ko ringtone nahi baj rahi | Collector panel refresh → permission screen mein notifications + ringtone Allow → phone silent mode OFF, volume up. iPhone ho toh Home Screen icon se kholo. |
| Booking aayi lekin kisi collector ko nahi gayi | Collector ONLINE hai? Aadhaar approved hai? Notifications Allow hain? Booking pending rahegi, tum admin se manually assign kar do — booking kabhi kho nahi sakti. |
| Admin password bhool gaye | Ghabrao mat. Supabase dashboard se reset ho sakta hai (developer/Muse ki madad lo). Password kahin likh kar mat rakho, lekin bhoolne par ye rasta hai. |
| Deploy par 429 error | Cloudflare rate limit hai. Thodi der (kuch minute se kuch ghante) ruk kar dobara deploy karo. |
| Koi feature kaam nahi kar raha | Screenshot lo, kya kiya tha woh likho, Muse/developer ko bhejo. Khud code mat chhedo. |
| Ajeeb login/activity dikhe | Turant password badlo, 2-step verification check karo, aur madad lo. |

**Golden rule:** Kuch bhi samajh na aaye toh pehle poochho, delete/reset baad mein. Delete ki hui cheez wapas nahi aati, poochha hua sawal hamesha kaam aata hai.

---

## 17. Roz / hafte ke kaam (owner checklist)

**Roz:**
- Admin Panel kholkar nayi bookings aur waiting bookings dekho.
- Koi booking atki ho toh collector assign karo.
- Naye collector ka Aadhaar aaya ho toh check karke approve/reject karo.

**Hafte mein:**
- Paisa hisaab dekho — resale, kharcha, profit admin mein daalo.
- Instagram @kabedwoul par 2–3 post/reel daalo.
- Customer feedback dekho, rates market se confirm karo.

**Mahine mein:**
- Brevo email limit aur Supabase data size check karo.
- Website file aur database ka backup lo.
- Rates update karo agar market badla ho.

---

## 18. Aage ke plan (jab tum bolo tabhi)

- WhatsApp OTP + company WhatsApp number
- Apna domain (kabedwoul.in)
- Play Store app, phir App Store
- Live collector tracking (map par collector dikhe)
- Rates page (jab asli rates pakke ho jayein)
- Company registration → Udyam → current account
- Mission YUVA form submit + pitch taiyaari
- AI model aur zyada photos par train karke accuracy badhana

**Yaad rakho:** Ye company tumhari hai. Muse sirf madadgar hai — faisla hamesha tumhara hoga. Har account tumhare email par hai, har access tumhare paas hai. Is file ko sambhal kar rakho, aur jab bhi kuch samajh na aaye, ye file khol kar padh lo.

*— KABEDWOUL Owner Guide, 31 December 2026*
*Your Scrap. Our Pickup. A Cleaner Kashmir.*
