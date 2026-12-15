# ALMA website (aloveformissionsabroad.com): rules for any chat

**This repo is the source of truth for the live website.** Netlify site `aloveformissionsabroad`
(id 47e0cd0c-fff6-426e-9fad-8ca90b2c06b7) publishes `main` automatically about a minute after a push.

## How to change the site
1. Edit the files here directly. The HTML is pre-built and minified, so use exact find-and-replace.
2. Every page has a Spanish twin under `es/`; change both.
3. Commit and push to `main`, then open the live page to check it.

## Never
- Never deploy by drag-and-drop or with the Netlify CLI to this site; publish only by pushing here.
- Never rebuild or publish from the old Astro project (the older "ALMA website" project chat). It's out of
  date and would wipe the flyers, Hub links, payments function and page cleanup.
- Never put keys or passwords in this repo. It's public.

## What lives where
- `_redirects`: Hub shortcuts (/hub/go and /signup go to hub.aloveformissionsabroad.com), live PDF flyers (/flyers/*),
  /sponsor goes to /give#sponsor, and the old missions and flyer pages.
- `_headers`: caching. Photos and videos are cached for a week, so give a replaced photo a new file name.
- `netlify/functions/gt-total.mjs`: reads the general Givebutter campaign total for the cataract bell (env GIVEBUTTER_API_KEY). The Giving Tuesday countdown markup was removed from every page in Dec 2026.
- `netlify/functions/gb-mission-fees.mjs`: Hub-only, key-gated list of volunteer giving payments the Hub matches (env MISSION_FEES_KEY). The function and its URL keep the old name; never show that name or its output on the site.
- Volunteer sign-up happens only in the Hub. There is no sign-up form on this site: every "Sign up" button links to
  hub.aloveformissionsabroad.com (mission buttons add ?join=<code>, Spanish pages add lang=es; /join?trip=<code>
  from the flyer QR codes passes the code on). A mission is optional. First-timers show as Requested until Mike or Ruth confirm.
- Header: Volunteer + Donate buttons on every page (no navy Hub button). The mobile menu's sign-in goes straight to the Hub.
- Forms: `contact` and `patrocinadores-guatemala` email mike@aacda.com. `hub-alert` (hidden, in hub.html) is posted by the
  Supabase function hub-alert, so new Hub sign-ups, mission requests and withdrawals email mike@aacda.com. Keep it.
  `hub-alert-es` (hidden, in es/hub.html) is the same alert in Spanish and emails Ruth (both her addresses).
  Netlify email notifications are set per form, so nobody gets both languages. Don't add an "any form" email.
  The old `volunteer-signup` form was removed.
- Flyers: PDFs are generated live from the Hub's missions by the Supabase `flyer` function (English only).
  Photos are in `img/flyer/`, and the source code is in the Hub repo.
- Missions on /volunteers: the cards update themselves from the Hub (`/api/missions.json`,
  Supabase function missions-public). To add, change or remove a mission, do it in the Hub, not here.
  A lead surgeon whose name ends in ? in the Hub is not confirmed yet: the card shows it in yellow with the ? (English is
  rebuilt from the Hub; the Spanish card keeps its translated names and drops the yellow once the Hub has no ?).
- "Get mission updates" form (`updates`) on Home and Give: the webhook stores the email in the Hub (Admin → Mailing list).
- Videos page (`videos.html`, `es/videos.html`): the five October 2026 films play in 1080p from `video/films/1080/` (H.264, location
  data removed; originals are in Mike's Google Photos). The 720p copies in `video/films/` are used when a phone has data saver
  on. Covers are in `img/films/` (-lg for the player). `teaser.mp4` is the silent hero loop (1080p on wider screens).
  The volunteers' film is in English, so `join-the-team.es.vtt` adds Spanish subtitles on the Spanish page. Each quote's
  "Hear" button jumps to that moment (`data-film` = film number from 0, `data-t` = seconds). English quotes are the
  films' own English subtitles, and Spanish quotes are the patients' exact words.
- Home video "What does ALMA do?" (`video/what-alma-does/`): high-quality streaming video (HLS, 1080p plus 540p for slow
  connections), played by a small script next to the video on index.html and es/index.html (Safari plays it natively;
  other browsers load hls.js from jsDelivr). The Google Drive link only shows if the video fails.
  Video and sound are separate: `hd/` and `sd/` are picture only, `en/` is the original sound and `es/` the Spanish
  voice-over (the original ducked under one woman's voice). `en.m3u8` is used on index.html and `es.m3u8` on es/index.html.
  The Spanish voice is a free digital voice (Kokoro, Apache 2.0) for now; Ruth is recording the script ("Narración en
  español: ¿Qué hace ALMA?" doc), and her recording replaces `es/` when it comes in.
- Upcoming trips block (`#trips`; `assets/trips-now.v1.css` + `assets/trips-now.v1.js`): a navy band with a white card per trip
  (big coral date badge, trip type, hospital, "Most needed", a coral "Sign up" button to the Hub with ?join=<code>, and a
  "Trip details" link to /volunteers#<code>; trips with dates TBA get a gold badge). It sits right after the hero on Home and at the very
  top of /volunteer-info (above the hero), EN + ES. Home's hero also has a coral "Next trip" pill that links to #trips. The cards in the
  HTML are only the first paint: the script refreshes them (and the pill) from `/api/missions.json` and hides trips whose end date has
  passed. Change trips and needs in the Hub, not here. If the HTML first paint drifts from the Hub, regenerate it from the script's
  `build()` (it works under node). The old trip list in the Home volunteer band was removed (it is now a "See the upcoming trips" link).
  /join's "Most needed now" refreshes from the same API.
- Sponsored spots (`sponsored.html`, `es/sponsored.html`, /sponsored; announced Dec 2026): ALMA sponsors one nurse and one
  surgical tech on each 2027 trip (April, June, October). They apply for the CHG grant and pay their
  own flight. People apply mainly by text to Mike's number (208) 818-4206 (sms: link with the questions filled in: name,
  specialty, trip, why), WhatsApp, or email (mike@aloveformissionsabroad.com, prefilled). There is no Instagram DM prompt.
  Home shows it first: a white "New" link at the top of the hero and a teal band right under the hero ("Text us to apply").
  Also linked from the Home volunteer band, /join, the /volunteers strip and every footer.
- Giving bar: the HTML starts on "Year-end giving" (data-state="ye"); its script switches to the general message on Jan 1, 2027.
- FAQs: give.html#faq and volunteers.html#faq (and es/), written only from facts already on the site, with FAQPage data
  for Google. Home links "Giving questions" to give.html#faq.
- Structured data: NGO on Home, Events added from the live missions on /volunteers, VideoObject for each film on /videos.
- Videos player: the address keeps #slug while a film is open (shareable), with Copy link / Share and a
  "Join a 2027 mission · $5" row when a film ends.
- Sponsors & donors page (`supporters.html`, `es/supporters.html`, short link /sponsors). Donor names come from
  Givebutter (2021 on); anonymous gifts are left out and amounts are never shown.
- Volunteer Hub: separate repo `eldonmiguel/alma-volunteer-hub` (hub.aloveformissionsabroad.com).

## Wording rules (Mike's standing rules)
- Never write "mission fee", "mission fee donation", "aporte de voluntario" or "cuota".
- Update Dec 7, 2026 (Mike): the volunteer trip cost may be shown on the site, on the Volunteer info page
  (`volunteer-info.html`, `es/volunteer-info.html`, "How it works: costs & what to expect") and related spots (volunteers, join,
  sponsored): the volunteer payment (trip contribution) is $2,000 for providers (physicians, dentists and advanced practice
  providers) and $1,500 for everyone else; volunteers also pay their own flight and food. Call it "volunteer payment" /
  "pago de voluntario" (also "trip contribution" / "contribución para la jornada"), never "the giving step".
- CHG grant wording (Mike, Dec 7, 2026): the CHG grant is "not meant to cover your volunteer payment" ("no es para cubrir tu pago
  de voluntario"). It's separate and only supplements ALMA's costs (administration, staff, hospital costs), above and beyond
  what the volunteer pays, so ALMA can keep the price low. Only licensed providers can apply, at least 60 days before the trip.
  Keep CHG's own quote ("Grant funds are paid directly to the nonprofit organization, not to the individual provider.") and the
  link to CHG's grant page, plus a short note that CHG has its own eligibility rules (check their site).
- Payment deadline or deposit: don't invent one, and don't say the Hub checklist shows a due date (it shows the amount only). Say the amount for your mission is shown on the volunteer's Hub checklist.
- Never "tent clinic". The approved trust line is "A modern private hospital with Guatemalan surgeons."
- Never "Your hands belong here". No DM or comment-to-DM prompts. No invented stats, quotes or patient details.
- Spanish: never "proveedor(es)" for health-care providers (in Guatemala it reads as "supplier"). Use "anestesiólogos y enfermeros anestesistas" for anesthesia providers and "profesionales de salud con licencia" for licensed providers ("proveedor de DAF" is fine: that is a company). Footer column heading is "Explorar".

## Spanish (es/ pages): Guatemalan Spanish, reviewed with Ruth
- Use informal tú everywhere ("Inscríbete", "Dona", "tu donación"), as Guatemalans do with volunteers. Never usted or vos.
  (Changed Dec 7, 2026, Mike; older pages may still have usted until they are updated.)
- Trips are "jornadas" (jornada quirúrgica), not "misiones". "Misión" only means ALMA's purpose ("Nuestra misión").
- "Portal de Voluntarios", never "Volunteer Hub". Operating room: "sala de operaciones". Surgical techs: "instrumentistas".
  Underserved: "comunidades de escasos recursos". CHG grant: "subvención".
- Translate everything, including schedules and button text. Write it the way a Guatemalan would say it, not word for word from English.
- The Hub's Spanish follows the same rules.

## Ideas
- Mike wants every chat to check ALMA's Instagram (@alma.missionsabroad) for ideas: current photos, stories,
  wording and what's coming up. Instagram blocks automated reading, so use Claude in Chrome on Mike's computer
  or ask him for screenshots.
- `assets/site-extra.v6.css` holds small style additions (the fingerprinted `about.*.css` is cached for a year;
  give a changed copy a new name, like site-extra.v7.css, and update the links).

## Brand and facts
- Turquoise #07B2AF is the main color, with pink #E74280 as the accent. Don't use navy in new materials.
- ALMA was founded by Mike Oswald and Dra. Vicky Loza. A Love For Missions Abroad Inc., 501(c)(3), EIN 83-2378971.
- Givebutter: general giving is make-a-donation-to-alma-m5gr1b. The Hub's own volunteer-giving campaign (slug
  mission-fee-donation-rbzuc5; the slug can only be renamed in Givebutter) is for volunteers inside the Hub, so never link it
  on the site and never send donors there. Donors who want to help a volunteer use the "Volunteer Sponsorship Program"
  (XMqoai); the "Mission Sponsorship Program" is 9hdpBj.
