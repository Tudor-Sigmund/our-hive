# Our Hive 💙💚 — setup guide

A little app for Tootie & Cutie Pa: photos of your day, hugs and kisses, a daily question,
"open when" letters, mood check-ins, a shared calendar, both your clocks, and a countdown
to the next visit. It works on Android **and** iPhone because it's a web app you install
to the home screen. No App Store needed.

Setup takes about 30 minutes, all on free accounts. You don't need to write any code.

---

## What's in this folder

| File | What it is |
|---|---|
| `index.html` | The whole app |
| `schema.sql` | Sets up the database (you paste it in once) |
| `manifest.webmanifest`, `sw.js`, `icon*.png`, `icon.svg` | Make it installable with a nice icon, and show phone notifications |

Two more setup files, `update-2.sql` and `notify-function.ts`, are kept **off GitHub** on purpose because they contain the private notification keys.
They're only pasted into Supabase (see Update 2 below).

---

## Step 1: Make the database (Supabase)

1. Go to **supabase.com** → *Start your project* → sign up (signing in with GitHub is easiest).
2. Click **New project**.
   - Name: `our-hive`
   - Database password: click *Generate* and save it in your password manager (you won't need it day to day)
   - Region: **Central EU (Frankfurt)** is fine for both of you
3. Wait about 2 minutes for it to finish setting up.
4. In the left sidebar open **SQL Editor** → **New query**. Open `schema.sql`, copy **everything**, paste it in, and press **Run**.
   You should see *"Success. No rows returned."*
5. **Lock the door now:** go to **Authentication → Sign In / Providers** and turn **off** "Allow new users to sign up" → Save.
   The website has no sign-up button at all. The only accounts that will ever exist are the two you make in Step 4.

## Step 2: Connect the app to the database

1. In Supabase go to **Project Settings** (gear icon) → **API Keys**.
2. Copy the **Publishable key** (starts with `sb_publishable_`).
   If you only see a *Create new API keys* button, click it first.
3. Go to **Project Settings → Data API** and copy the **Project URL** (looks like `https://abcdefgh.supabase.co`).
4. Open `index.html` in any text editor (Notepad is fine) and find the `CONFIG` section near the top of the script.
   Paste the two values between the quotes:

   ```js
   supabaseUrl: 'https://abcdefgh.supabase.co',
   supabaseAnonKey: 'sb_publishable_xxxxxxxxxxxx',
   ```

   The publishable key is designed to sit in public web pages. Your data is protected by the
   login and the security rules in `schema.sql`, so it's fine for this to be visible.

## Step 3: Put it online (GitHub Pages, free)

1. Go to **github.com** and sign up or sign in.
2. Click **+** (top right) → **New repository**.
   - Name: `our-hive`
   - **Public** (free GitHub Pages needs a public repo; the code is public but your photos and messages are not)
   - Click **Create repository**
3. On the new repo page click **uploading an existing file**. Drag in **all the files from this folder**, then click **Commit changes**.
4. Go to **Settings → Pages**. Under *Build and deployment* choose **Deploy from a branch**, branch **main**, folder **/ (root)** → **Save**.
5. After about a minute your app is live at:
   **`https://YOUR-GITHUB-USERNAME.github.io/our-hive/`**
6. Back in Supabase: **Authentication → URL Configuration** → set **Site URL** to that address → Save.

## Step 4: Make your two accounts

In Supabase go to **Authentication → Users → Add user → Create new user**, and tick **Auto Confirm User**. Do this twice:

- **You:** your email and your password
- **Her:** her email and a temporary password (she can change it inside the app later)

## Step 5: Set it up for the surprise 🎁

1. On your Android phone, open the link in **Chrome** and sign in with **your** account.
   You'll be asked "Who's this?" → choose **Tootie**.
2. Tap Chrome's **⋮ menu → Add to Home screen / Install app**.
3. On the Today screen there's a honey-coloured card: **Write her a welcome note**. Write it from the heart.
   It pops up full screen, once, the first time she opens the app. Use **Preview what she sees** to check it.
4. Make it feel lived in: post your breakfast, write her 2–3 "open when" letters, set the next visit in the
   calendar so the countdown is running, and send a hug (she'll see it right after your welcome note).

**Sending it to her:** send her the link plus her email and temporary password. For example:

> I made us something 💙💚 Open this on your iPhone in **Safari**: https://YOUR-GITHUB-USERNAME.github.io/our-hive/
> Your login: *her email* / *temporary password*

The app guides her from there. On a phone it first shows step-by-step instructions for adding it to the Home Screen
(the iPhone steps match iOS 26, where Share is inside the ••• menu). Then she opens it from the new icon and signs in
*there*, because on iPhone the Home Screen app keeps its own sign-in, separate from Safari's.
She's set up as Cutie Pa automatically, your welcome note opens, and the app asks her to turn on notifications
and set her location. She stays signed in from then on, and can pick her own password with **Change password**
at the bottom of the Today screen.

## How private is it?

- **Everything personal is behind the login:** photos, messages, answers, letters, moods and the calendar.
  Without one of your two accounts, the site shows only a sign-in box.
- **Nobody can create an account,** because sign-ups are turned off (Step 1.5) and the site has no sign-up form.
- **Photos are in a private storage bucket.** They're only reachable through short-lived links handed to a signed-in user.
- The app's code (the empty shell, your nicknames and the question list) sits in a public GitHub repo, since free
  GitHub Pages needs one. The site also tells search engines not to list it. Your welcome note and letters live in
  the database, not the code.

---

## Update 2: phone notifications + "where we are"

**What's new**
- 🔔 **Phone notifications** for hugs and kisses, new posts, question answers and replies, letters, new dates or visits, mood check-ins and location changes (not for logged calls).
- 📍 **Where we are:** tap your own clock on the Today screen to set your city. You can type it or use *Use my current location* (only the city is shared, never your exact spot).
  Clocks follow you when you travel, posts remember the local time they were taken, you'll see how many km apart you are,
  and the monthly recap lists where you both were. If your phone switches time zones, the app asks whether you're travelling.

**Setup (about 10 minutes)**

1. **Update the site:** on GitHub, *Add file → Upload files*, drag in the new **`index.html`** and **`sw.js`** → *Commit changes*.
2. **Update the database:** Supabase → **SQL Editor** → New query → paste all of **`update-2.sql`** → **Run**.
3. **Add the notification sender:** Supabase → **Edge Functions** → **Deploy a new function** → **Via Editor**.
   - Name it exactly **`notify`**
   - Delete the example code, paste in all of **`notify-function.ts`**, and click **Deploy function**.
4. **Let the database call it:** open the `notify` function → its **Details** / settings → turn **off** *Enforce JWT verification* (sometimes labelled *Verify JWT*) → **Save**.
   (The function checks its own secret password instead, so it stays protected.)
5. **Turn notifications on, on each phone:**
   - **Android:** open Our Hive → tap **Turn on** on the green card → **Allow**.
   - **iPhone:** she must open Our Hive **from the Home Screen icon** (not Safari) → **Turn on** → **Allow**.
   A "Notifications are on 💙💚" message confirms it worked.
6. **Test it:** send her a hug and her phone should buzz (and the other way round).

⚠️ `update-2.sql` and `notify-function.ts` contain your private notification keys. **Don't upload them to GitHub.** Only `index.html` and `sw.js` go there.

**If notifications don't arrive:** in Supabase open **Edge Functions → notify → Logs**.
- *401* means the JWT setting in step 4 is still on.
- No entries at all means step 2 didn't run fully, or the other phone never tapped "Turn on".

---

## Update 3: reactions, comments, notes, smarter + button, 12-hour clock

**What's new**
- 😍 **Reactions:** hold any post (or tap the little ☺+ button) for a quick bar with your most-used emojis first; **＋** opens the full set. Tap a reaction chip to add or remove yours.
- 💬 **Comments** on every post. The last two show in the feed; tap 💬 for the whole thread.
- 📝 **Notes:** a shared, Keep-style board (new **Notes** tab). Text notes or checklists, colours, pinning and search. Either of you can edit anything; it saves as you type.
- ➕ The **+ button fits the page:** a post on Today/Feed, a letter on Letters, an event on Calendar, a note on Notes (hidden on Question).
- 🕐 **12h / 24h switch** at the top right of the Today screen. It changes every time shown in the app (saved per phone).
- 🔔 New notifications for reactions on your posts, comments, and new notes.

**Setup (about 5 minutes)**
1. **GitHub:** upload the new **`index.html`** (and this README) → *Commit changes*.
2. **Supabase → SQL Editor → New query:** paste all of **`update-3.sql`** → **Run**.
3. **Supabase → Edge Functions → notify → Code:** replace everything with the new **`notify-function.ts`** → **Deploy**.
   Afterwards, check under **Details** that *Verify JWT with legacy secret* is still **off**.
4. Close and reopen the app on both phones to pick up the update.

⚠️ As before, `update-3.sql` and `notify-function.ts` contain private keys. Keep them off GitHub.

---

## Update 4: past question threads, editing calendar items, notifications for changes

**What's new**
- Past daily questions open into the full conversation (read-only). Replies close when the day's question does.
- Calendar items have an **Edit** button (title, date, time, type, call length, note).
- When a date or visit is moved, renamed or changes type, the other person gets a notification, e.g.
  "📅 Tootie moved Movie night · Now Mon 21 Dec at 15:30 (was Tue 1 Dec at 20:00)". Note-only edits and call edits stay quiet.

**Setup (about 3 minutes)**
1. **GitHub:** upload the new **`index.html`** (and this README).
2. **Supabase → SQL Editor → New query:** paste all of **`update-4.sql`** → **Run**.
3. **Supabase → Edge Functions → notify → Code:** replace everything with the new **`notify-function.ts`** → **Deploy**, then check *Verify JWT with legacy secret* is still **off**.

⚠️ `update-4.sql` and `notify-function.ts` contain private keys. Keep them off GitHub.

---

## Update 5: answer missed daily questions

- Missed a day? Under **Past questions** on the Question tab, any question you haven't answered (last 14 days) shows a **Your turn** tag and an answer box.
  Answering reveals the other person's answer right away and marks yours "answered late". Replies on closed questions stay closed.
- Daily answers and question replies have no length limit, and the answer box grows as you type.

**Setup:** upload the new **`index.html`** to GitHub. Then in Supabase → **Edge Functions → notify → Code**, paste the new **`notify-function.ts`** → **Deploy**
(so a late answer notifies as "answered a past question" instead of "today's question"), and check *Verify JWT with legacy secret* is still **off**.

---

## Update 6: several photos per post (carousels)

- Pick up to **10 photos** when posting (remove any from the preview strip before you post).
- Posts with several photos become a swipeable **carousel** with dots and a "2/4" counter (arrow buttons on computers).
  Tap a photo to open it full screen and swipe through the rest.
- Thumbnails on Today show how many photos a post has; the monthly recap collage includes every photo.

**Setup (in this order):**
1. **Supabase → SQL Editor → New query:** paste **`update-6.sql`** → **Run**. Do this *first*, or multi-photo posts will fail to save.
2. **GitHub:** upload the new **`index.html`** (and this README).
3. **Supabase → Edge Functions → notify → Code:** paste the new **`notify-function.ts`** → **Deploy** (notifications then say "· 3 photos"),
   and check *Verify JWT with legacy secret* is still **off**.

---

## Changing things

Everything personal is in `CONFIG` at the top of the script in `index.html`:

- `name`, `pet` (nicknames used in greetings, rotating daily), `city`, `tz` (time zone)
- `questionTz`: when the daily question changes (now midnight Ontario = 6am Zurich)
- `appName`

The list of daily questions (`QUESTIONS`) and the "open when" suggestions sit just below it.
To update the live app, edit the file and upload it to the GitHub repo again (Add file → Upload files).

## Good to know

- **Free limits:** Supabase's free plan includes 1 GB of photo storage. Photos are shrunk before
  upload (to about 200–400 KB each), so that's a few thousand photos. Free projects pause after
  a week with no activity, which daily use prevents.
- **Times:** each post shows the time where it was taken and your local time.
- **Preview mode:** with `supabaseUrl` left empty, the app runs on sample data saved only in that browser.
