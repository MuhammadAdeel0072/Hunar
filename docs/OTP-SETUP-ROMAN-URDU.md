# Hunar Near Me v5.1 — Real SMS OTP Setup Guide (Roman Urdu)

Ye guide Hunar Near Me v5.1 ke liye hai. Is app mein OTP **Firebase Phone Auth**
se jata hai: jo bhi user apna mobile number likhe, usi number par automatically
SMS mein 6-digit code aata hai. Koi pehle se feed kiya hua number nahi, koi demo
code screen par nahi, aur code app ke andar kahin likha hua nahi hai — code
Google bhejta hai aur Google hi verify karta hai.

Prices aur rules 12 December 2026 ko official pages se check kiye gaye thay;
prices badal sakti hain, is liye billing on karne se pehle official pricing page
dobara dekh lena. Sources guide ke akhir mein hain.

---

## Do tareeqay — Email ya Mobile, user ki marzi

Is app mein account verify karne ke **do barabar tareeqay** hain, register karte
waqt user khud choose karta hai:

1. **Email se verify** — naam + email + password likho, Firebase us email par
   verification link bhejta hai. Mail mein link par tap karo, phir app mein
   "I have verified" dabao. Is ke liye Firebase Console mein
   **Authentication → Sign-in method → Email/Password ENABLE** hona lazmi hai.
2. **Mobile number se verify** — jo bhi number likho, usi par SMS OTP auto
   aata hai (neechay wali poori guide isi ke liye hai: Phone provider +
   Blaze billing + SHA fingerprints).

Login bhi dono tareeqon se hota hai (email+password ya mobile+password), aur
password bhool jao to reset bhi email link se ya SMS code se ho sakta hai.
Ek hi account par dono tareeqay baad mein Profile se add bhi ho sakte hain —
email wale account mein mobile add karo, mobile wale mein email add karo.
Profile mein dono par **Verified** badge nazar aata hai.

**Verification mail ke baray mein zaroori baatein:**

- Mail kis naam se aayegi, ye **tumhare apne Firebase project** ki settings se
  aata hai. Agar tumhein kisi aur project (maslan kisi doosri app) ki
  verification mail mili thi, to wo usi project ke naam se thi — Hunar ki
  mail Hunar wale project ke naam se aayegi jab Email/Password enable hoga.
- Mail ka text/name badalna ho to: Firebase Console → Authentication →
  **Templates** → Email address verification — wahan app ka naam aur message
  apni marzi se likh sakte ho.
- **Verification link wali mail ka screenshot kisi ko publicly mat bhejo** —
  link mein ek one-time code hota hai; jis ke paas link gaya, wo tumhara
  email verify kar sakta hai.
- Mail na aaye to Spam/Junk folder check karo, phir app mein Resend dabao
  (60 second ka wait hota hai).

---

## 1. Pehle sach wali baat (lazmi parho)

**Real OTP ke liye Firebase Phone Auth + Blaze billing lazmi hai. Sirf code
akela kisi number par SMS nahi bhej sakta.**

- SMS bhejna mobile networks (Jazz, Zong, Telenor, Ufone) ka kaam hai. App ya
  code khud kisi ke phone par SMS nahi bhej sakta; beech mein hamesha ek
  service hoti hai jis ka in networks se connection hota hai. Is app mein wo
  service **Firebase (Google)** hai.
- Firebase par phone SMS **Spark (free) plan par nahi chalta**. Project ko
  **Blaze (pay-as-you-go)** plan par upgrade karna parega, yani billing account
  / card lagana parega. Bina billing ke OTP send hi nahi hoga — app error degi.
- Har SMS ki qeemat hai: Pakistan ke liye **$0.20 per SMS** (official Identity
  Platform pricing, 12 Dec 2026 ko check ki gayi). Rozana ke **pehle 10 SMS
  bill nahi hote**, us ke baad har SMS bill hota hai. Resend bhi naya SMS hai,
  us ki bhi qeemat lagti hai.
- **"Free unlimited OTP har number par" real nahi hota.** Jo bhi ye dawa kare,
  wo ya to sirf chand pehle-se-feed numbers par code bhejta hai, ya code screen
  par dikha deta hai — dono hi wo system hain jo aap ne reject kiye thay. Is
  app mein aisa kuch nahi hai.
- Matlab: code tayyar hai, lekin SMS tabhi jayega jab **aap ke apne Firebase
  project** mein Phone sign-in on ho, billing lagi ho, aur app ki signing
  fingerprints register hon. Ye guide wahi steps batati hai.

---

## 2. "OTP nahi aa raha" — diagnostic checklist (isi order mein check karo)

Agar app mein number likhne par OTP nahi aa raha, to neeche wale steps **isi
order mein** ek ek karke check karo. Zyada tar masla pehle 4 steps mein hi hota
hai. Har step ke baad app band karke dobara kholo aur phir try karo.

### Step 1 — `google-services.json` tumhare apne project ki hai?

Repo mein `android/app/google-services.json` pehle se mojood hai. Ye file app ko
batati hai ke wo kis Firebase project se baat kare.

- Firebase Console kholo aur apna project select karo. Project settings
  (gear icon) mein project ka naam/ID dekho.
- Agar repo wali file kisi aur ke project ki hai, to OTP us project par jayega
  jahan tumhara control nahi — billing, Phone setting, kuch bhi tumhare hath
  mein nahi hoga.
- **Apni file lene ka tareeqa:** Firebase Console → Project settings → **Your
  apps** → Android app (`pk.hunarnearme.hunar_near_me`) → **Download
  google-services.json**. Download ki hui file ko repo mein
  `android/app/google-services.json` par purani file se **replace** kar do,
  phir APK dobara banao (Section 3, step 9).
- Note: ye file secret nahi hai, repo mein reh sakti hai. Lekin ye **tumhare**
  project ki honi chahiye.

### Step 2 — Phone sign-in ENABLE hai?

1. Firebase Console → left menu **Authentication** → **Sign-in method** tab.
2. Providers ki list mein **Phone** par click karo.
3. **Enable** wala switch ON karo aur **Save** dabao.
4. Sath mein **Email/Password** bhi Enable kar do — email se register/login
   aur password reset ke liye ye lazmi hai, aur OTP verify honay ke baad
   password usi account se link hota hai, taake baad mein "mobile + password"
   se login ho sake.

Agar Phone enable na ho to app ye error dikhati hai: *"Phone verification is
not set up yet: Phone sign-in is switched off for this app, so no code was
sent…"*

### Step 3 — Blaze billing upgrade ho gaya?

1. Firebase Console → neeche left corner mein plan ka naam dikhta hai. Agar
   **Spark** likha hai to **Upgrade** par click karo.
2. **Blaze (pay-as-you-go)** select karo, billing account banao/select karo aur
   card lagao.
3. **Budget alert lazmi lagao:** Google Cloud Console → **Billing → Budgets &
   alerts → Create budget**. Masalan $10 ya $20 ka monthly budget rakho aur
   email alerts on karo, taake SMS usage achanak barh jaye to foran pata chal
   jaye. (Budget alert sirf khabar deta hai, kharcha khud nahi rokta — is liye
   alert wali email par nazar rakhna.)
4. Cost yaad rakho: Pakistan **$0.20 per SMS**, rozana pehle **10 SMS free**
   (bill nahi hote). 1000 OTP ≈ **$200** (rozana wale 10 free minus kar ke
   kuch kam). Detail Section 7 mein hai.

Agar billing na lagi ho to app ye error dikhati hai: *"Phone verification is
not set up yet: SMS billing is not enabled on the Firebase project, so no code
was sent…"* — is ka matlab hai Step 3 reh gaya hai.

### Step 4 — SHA-1 aur SHA-256 fingerprints register hain?

Ye sab se zyada bhoola jane wala step hai. Firebase ko pata hona chahiye ke SMS
mangne wali app waqai tumhari signed app hai. Is ke liye signing key ke
fingerprints project mein register karne parte hain, warna OTP send nahi hota
(ya reCAPTCHA / "app not authorized" type error aata hai).

1. Firebase Console → Project settings (gear icon) → **Your apps** → Android
   app (`pk.hunarnearme.hunar_near_me`) select karo.
2. **Add fingerprint** par click karo aur SHA-1 value paste karke Save karo.
3. Dobara **Add fingerprint** karke SHA-256 value bhi add karo.
4. Is build ke fingerprints ye hain:
   - SHA-1: `4A:3F:85:9A:18:C4:88:26:F9:13:87:C4:CE:E0:DA:20:17:06:2E:5A`
   - SHA-256: `FC:FB:BF:45:92:29:31:5A:5B:04:DF:98:B3:7F:CA:1E:8F:FB:6B:A8:2D:FB:1D:61:0E:A4:A0:3A:D8:F4:72:42`
5. Fingerprint add karne ke baad **google-services.json dobara download** karke
   `android/app/` mein replace karo aur APK dobara banao.

**Zaroori note:** Upar wale fingerprints usi key ke hain jis se ye APK sign hua
hai. Agar tum apni **release key** se sign karo ge (Play Store ya final release
ke liye), to **us key ke SHA-1 aur SHA-256 bhi** isi tarah Add fingerprint
karne honge, aur `google-services.json` dobara download karna hoga. Har signing
key ke fingerprints alag hote hain — debug key wale fingerprints release APK par
kaam nahi karenge.

Apne computer par fingerprints nikalne ka command (project folder mein):

```
cd android
./gradlew signingReport
```

### Step 5 — Package name match karta hai?

Firebase Console mein Android app ka package name bilkul
**`pk.hunarnearme.hunar_near_me`** hona chahiye — ek letter ka farq bhi OTP
rok dega. Project settings → Your apps mein ye naam check kar lo.

### Step 6 — Number sahi format mein likha hai?

- App `03XX-XXXXXXX` aur `+92` dono format samajhti hai aur khud `+92` mein
  badal deti hai.
- Phir bhi check karo: number ke digits pure hain (11 digits `03` se shuru),
  koi digit ulta to nahi likha, aur SIM usi phone mein on hai jis par SMS
  expect kar rahe ho. Signal check karo, aur SMS inbox full to nahi.
- Kuch numbers par network ki taraf se SMS dair se aata hai — 1–2 minute wait
  karke dekho, phir resend karo (resend 60 second ke baad hi hota hai).

### Step 7 — Quota / too-many-requests / reCAPTCHA

- **Too many requests:** Ek hi number ya ek hi phone se bar bar OTP mangne par
  Firebase kuch dair ke liye rok deta hai. Ye security hai. Thori dair (kuch
  minute se kuch ghante tak) ruk kar try karo, bar bar button na dabao.
- **Daily quota:** Firebase Authentication par rozana SMS ki had hai (Identity
  Platform upgrade ke baghair 3,000 SMS/day). Demo/launch ke shuru mein ye had
  aam tor par masla nahi banti.
- **reCAPTCHA / Play Integrity:** Kabhi kabhi Firebase app ki tasdeeq ke liye
  browser mein reCAPTCHA khol deta hai — ye normal hai, use mukammal karo, phir
  SMS aayega. Agar har dafa reCAPTCHA aaye ya "app not authorized" error aaye,
  to Step 4 (fingerprints) dobara check karo — aam tor par wahi reh gaya hota
  hai.

---

## 3. Full setup from scratch (agar project hi naya banana hai)

Agar tumhara apna Firebase project abhi bana hi nahi, ya repo wali
`google-services.json` kisi aur project ki nikli, to ye poora setup ek dafa
kar lo:

1. **Project banao:** https://console.firebase.google.com → **Add project** →
   naam `Hunar Near Me` (ya jo chaho) → steps mukammal karo.
2. **Blaze upgrade:** Project khul jaye to neeche left se **Upgrade** → Blaze
   plan → billing account/card lagao → budget alert bhi laga lo (Section 2,
   Step 3).
3. **Android app add karo:** Project overview → Android icon → package name
   **`pk.hunarnearme.hunar_near_me`** likho → **Register app**.
4. **google-services.json download karo** aur repo mein
   `android/app/google-services.json` par rakh do (purani file replace).
5. **Phone enable karo:** Authentication → Sign-in method → **Phone** Enable →
   Save. **Email/Password** bhi Enable kar do.
6. **SHA fingerprints add karo:** Project settings → Your apps → Android app →
   **Add fingerprint** → SHA-1 aur SHA-256 dono add karo (values Section 2,
   Step 4 mein hain). Phir `google-services.json` **dobara download** karke
   replace kar do.
7. **Firestore banao:** Left menu **Firestore Database** → Create database →
   **production mode** → location qareeb wali select karo (masalan asia-south).
8. **Rules aur functions deploy karo:** Apne computer par, usi Google account
   se login karke jis ka project hai:

   ```
   firebase login
   firebase use <tumhara-project-id>
   firebase deploy --only firestore:rules
   cd functions
   npm install
   npm run build
   cd ..
   firebase deploy --only functions
   ```

   Deploy sirf project owner ke account se hota hai — ye step koi aur tumhari
   jagah nahi kar sakta.
9. **APK dobara banao:** `google-services.json` badalne ke baad purana APK kaam
   nahi karega. Naya build banao aur phone par install karo:

   ```
   flutter pub get
   flutter build apk --release
   ```

10. **Test karo:** Section 4 ke mutabiq pehle apna number, phir family ka
    doosra number.

---

## 4. Test karna — sabit karo ke system real hai

1. App kholo, **apne number** se register karo. Thori dair mein SMS aana
   chahiye jis mein 6-digit code hoga. (SMS ka text Google tay karta hai, app
   nahi — aam tor par code ke sath app/project ka naam aata hai.)
2. Wo code app mein likho — account ban jana chahiye. Kuch phones par code
   khud bhi bhar jata hai (auto-retrieval); ye bhi normal hai.
3. Phir **kisi family member ke number** se register karke dekho — aisa number
   jo pehle kahin feed nahi kiya gaya. Us number par bhi SMS aaye to samjho
   system real hai: OTP har number par jata hai, sirf tumhare number par nahi.
   Yahi is poore setup ka asal test hai.
4. Expected behavior:
   - **Resend 60 second** se pehle nahi hota; timer khatam honay par naya code
     manga ja sakta hai. Naya code mangne par purana code bekaar ho jata hai.
   - Ghalat code likhne par app mana karegi.
   - Code kuch minute baad expire ho jata hai; expire ho jaye to resend karo.
   - Har send/resend ek SMS hai aur bill hota hai (rozana pehle 10 free ke
     baad) — test mein bhi fazool resend na karo.

---

## 5. Warning — "Test phone numbers" production method NAHI hai

Firebase Console → Authentication → Sign-in method → Phone mein **test phone
numbers** add karne ka option hota hai: tum ek number aur us ka fixed code pehle
se likh dete ho, aur us number par SMS bheje baghair wahi code chal jata hai.

**Ye bilkul wahi selective / pre-fed number system hai jo tum ne reject kiya
tha.** Is se sirf wohi numbers "verify" hote hain jo tum ne pehle se feed kiye
hon; koi real user apne number par OTP nahi pa sakta.

- Test numbers **sirf development testing** ke liye hain (masalan bina SMS
  kharch kiye screen check karna).
- Demo/viva mein test number ko real OTP keh kar mat dikhao — supervisor kisi
  doosre number par try karega to system fail ho jayega.
- Production ka ek hi tareeqa hai: Phone enable + Blaze billing + fingerprints,
  phir real SMS har number par.

---

## 6. Troubleshooting table — app ke error messages ke hisab se

| App mein error / masla | Matlab | Kya karo |
|---|---|---|
| *"Phone verification is not set up yet: SMS billing is not enabled on the Firebase project…"* | Project Spark plan par hai; phone SMS ke liye billing lazmi hai | Section 2 Step 3: Blaze upgrade + budget alert |
| *"Phone verification is not set up yet: Phone sign-in is switched off for this app…"* | Authentication mein Phone provider off hai | Section 2 Step 2: Phone Enable karke Save karo |
| *"Phone verification is not set up yet for this app build (app signature not registered)…"* | App ki signing fingerprint project mein register nahi | Section 2 Step 4: SHA-1 + SHA-256 add karo, `google-services.json` dobara download karo, APK dobara banao |
| *"Enter a valid Pakistani mobile number, for example 03XX XXXXXXX"* / *"This mobile number is not valid…"* | Number ka format ghalat hai | Sahi Pakistani number likho: `03XX-XXXXXXX` ya `+92 3XX XXXXXXX` |
| *"Too many attempts. Wait a few minutes and try again."* (`too-many-requests`) | Ek hi number/phone se bohat zyada koshishein ho gayi hain | Kuch dair ruk kar try karo; bar bar resend na dabao |
| *"SMS limit for today is finished…"* (`quota-exceeded`) | Rozana SMS quota khatam ho gaya | Agle din try karo, ya Identity Platform upgrade par ghoor karo; budget alert check karo |
| *"The code you entered is wrong…"* (`invalid-verification-code`) | Code ghalat likha hai, ya naya code mang liya tha | Sab se akhri SMS wala code likho; naya code mangne par purana bekaar ho jata hai |
| *"This code has expired. Tap Resend…"* (`session-expired`) | Code ki muddat khatam ho gayi | 60 second ke baad resend karke naya code mangao |
| *"Verification check failed…"* (`captcha-check-failed`) / reCAPTCHA khulta hai | Firebase app ki tasdeeq kar raha hai | reCAPTCHA mukammal karo aur dobara try karo; har dafa aaye to Section 2 Step 4 (fingerprints) dobara check karo |
| *"No internet connection…"* | Phone par internet nahi hai | Connection check karke dobara try karo |
| *"Something went wrong. Please try again."* | Koi aam sa error | Section 2 ki checklist order se dobara chalao, khaas tor par Step 1, 4 aur 5 |
| SMS aya hi nahi, error bhi nahi | Network dair, ghalat digit, ya SIM band | Number dobara check karo, signal dekho, 1–2 minute wait karke resend karo; doosre number par test karke dekho ke masla number ka hai ya setup ka |
| *"This number already has an account. Please log in."* | Number pehle se registered hai | Login karo; bhool gaye ho to forgot-password wala rasta use karo |
---

## 7. Cost ki example — 1000 OTP kitne ke?

Firebase route (jo is app mein laga hai):

- Pakistan rate: **$0.20 per SMS**; rozana pehle **10 SMS bill nahi hote**.
- **1000 OTP ≈ $200** (agar ye 1000 SMS kai dinon mein bante hain to rozana
  wale 10 free minus ho kar kuch kam ho jayega; ek hi din mein 1000 bhejo to
  990 bill honge ≈ $198).
- Har resend bhi naya SMS hai. Isi liye app mein resend par 60 second ki
  pabandi hai, taake koi balance zaya na kar sake.
- Budget alert lazmi rakho (Section 2 Step 3), taake koi bot ya ghalti se
  zyada SMS jayein to foran khabar mil jaye.

### Doosra option (sirf documented alternative — is build mein nahi laga)

Pakistan ke local SMS gateways Firebase se saste hain, masalan research ke
mutabiq **VeevoTech Rs. 2–3.5 per SMS** (account banane par free testing
credits; apna brand sender/masking chahiye to setup Rs. 3,000 + saalana
renewal Rs. 2,000), aur SendPK ka Short Code OTP route Rs. 4.80/SMS (minimum
Rs. 10,000 package + NTN/authorization). 1000 OTP local gateway par takreeban
**Rs. 2,000–3,500** ke parenge, jab ke Firebase par wohi 1000 OTP ≈ **$200**
hain.

Lekin wazeh rahe: **is v5.1 build mein OTP Firebase Phone Auth se jata hai** —
tum ne yahi route choose kiya tha. Local gateway lagana ho to wo alag kaam hai
(server-side OTP flow banana parega); sirf account bana lene se is app ka OTP
gateway par nahi chala jayega. Jab tak aisa faisla na ho, upar wala Firebase
setup hi production ka tareeqa hai.

---

## 8. Security notes (lazmi)

- **OTP code kisi se share na karo** — na call par, na message par. Hunar Near
  Me ki team kabhi OTP nahi mangegi. Jo mange, wo fraud hai.
- **Billing account aur Firebase project tumhare apne naam par rakho.** Project
  jis ke account mein hai, control usi ka hai.
- **Service-account key ya koi secret file repo/GitHub par kabhi upload na
  karo.** `google-services.json` theek hai (ye secret nahi), lekin
  service-account JSON, `.env` files aur keystore bilkul nahi.
- Budget alert ki email par nazar rakho — achanak SMS barh jayein to koi
  abuse kar raha ho sakta hai; Firebase Console mein Authentication usage
  check karo.

---

## Sources (12 December 2026 ko check kiye gaye)

- Google Identity Platform SMS pricing (Pakistan $0.20/SMS, rozana pehle 10
  SMS bill nahi hote): https://cloud.google.com/identity-platform/pricing
- Firebase Authentication limits (phone SMS sirf Blaze plan par; 3,000
  SMS/day cap Identity Platform upgrade ke baghair):
  https://firebase.google.com/docs/auth/limits
- VeevoTech Pakistan pricing (Rs. 2–3.5/SMS, free testing credits, masking
  setup Rs. 3,000 + renewal Rs. 2,000): https://www.veevotech.com/vt_sms_api
  aur https://www.veevotech.net/vt_sms_api
- SendPK pricing (Short Code OTP Rs. 4.80/SMS, minimum Rs. 10,000, NTN +
  authorization): https://sendsms.pk/price.php
