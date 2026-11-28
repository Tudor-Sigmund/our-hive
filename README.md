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
| `manifest.webmanifest`, `sw.js`, `icon*.png`, `icon.svg` | Make it installable with a nice icon |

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
> Sign in with *her email* / *temporary password*, then tap Share → **Add to Home Screen**.

When she signs in she's set up as Cutie Pa automatically, your welcome note opens, and she stays signed in
from then on. She can pick her own password with **Change password** at the bottom of the Today screen.

## How private is it?

- **Everything personal is behind the login:** photos, messages, answers, letters, moods and the calendar.
  Without one of your two accounts, the site shows only a sign-in box.
- **Nobody can create an account,** because sign-ups are turned off (Step 1.5) and the site has no sign-up form.
- **Photos are in a private storage bucket.** They're only reachable through short-lived links handed to a signed-in user.
- The app's code (the empty shell, your nicknames and the question list) sits in a public GitHub repo, since free
  GitHub Pages needs one. The site also tells search engines not to list it. Your welcome note and letters live in
  the database, not the code.

---

## Changing things

Everything personal is in `CONFIG` at the top of the script in `index.html`:

- `name`, `pet` (nicknames used in greetings, rotating daily), `city`, `tz` (time zone)
- `questionTz`: when the daily question changes (now midnight Ontario = 6am Zurich)
- `appName`

The list of daily questions (`QUESTIONS`) and the "open when" suggestions sit just below it.
To update the live app, edit the file and upload it to the GitHub repo again (Add file → Upload files).

## Good to know

- **Notifications:** this first version updates live while the app is open, and greets you with any
  hugs and kisses you missed when you open it. Phone notifications (a buzz when she sends a hug)
  need one more server piece; that's the natural next step.
- **Free limits:** Supabase's free plan includes 1 GB of photo storage. Photos are shrunk before
  upload (to about 200–400 KB each), so that's a few thousand photos. Free projects pause after
  a week with no activity, which daily use prevents.
- **Times:** each post shows the time where it was taken and your local time.
- **Preview mode:** with `supabaseUrl` left empty, the app runs on sample data saved only in that browser.
