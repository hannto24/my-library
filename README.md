# My Library: shared library with Google accounts (free)

Sign in with Google, search books other readers uploaded, add them to your lists, or upload your own. Every book exists once in the shared catalog (no duplicates). Your status, progress, notes, quotes, ratings and history are private to your Google account. Books can be read online or saved for offline reading.

## 1. GitHub Pages
Create a repository, upload everything in this folder (keep `icons/`), then **Settings > Pages** > branch `main`, folder `/ (root)`. Your app is at `https://YOUR-USERNAME.github.io/REPO-NAME/`.

## 2. Supabase project (free)
1. Sign up at https://supabase.com and click **New project** (free plan). Save the database password.
2. **SQL Editor > New query**: paste all of `setup.sql` and click **Run**. This creates the tables, the private `books` bucket and the access rules.

## 3. Google sign-in
1. https://console.cloud.google.com > create or pick a project > **APIs & Services > OAuth consent screen** (External, add your email) > then **Credentials > Create credentials > OAuth client ID > Web application**.
2. Under **Authorized redirect URIs** add: `https://YOUR-PROJECT-REF.supabase.co/auth/v1/callback` (Supabase shows this exact address on the Google provider page).
3. Copy the **Client ID** and **Client secret**.
4. In Supabase: **Authentication > Sign In / Providers > Google**: switch on, paste both, Save.
5. **Authentication > URL Configuration**: set **Site URL** to your GitHub Pages address and add the same address under **Redirect URLs**.

## 4. Connect the app
In Supabase **Project settings > API**, copy the **Project URL** and the **anon public** key into `supabase-config.js` (edit the file on GitHub and commit). In `sw.js` bump `mylib-v4` to `mylib-v5` so installed copies refresh.

## 5. Use it
Open the app > **Profile > Sign in with Google**. Add book > **Search shared library** to find existing books, or **Upload EPUB or PDF** / **Add manually**. On a book: start reading online, or **Save for offline** to keep the file on this device. Sign in with the same Google account on your phone and computer to sync.

## Good to know
- One Google account = one library. Switching accounts inside the app was removed on purpose.
- Duplicates are blocked by matching title + first author (subtitle in brackets ignored) and by the file's fingerprint. Your own copy of an existing book is linked to the shared entry instead of added again.
- Uploads are shared with every signed-in user. Only upload files you are allowed to share.
- Your private data is protected by database rules, but as the project owner you can technically read the database. Tell people who use your copy.
- Free plan limits (storage, bandwidth, per-file size, and projects pausing when unused) change over time. Check supabase.com/pricing.
- Anything added before you signed in is copied into your account on first sign-in.
- "Comments" are your quotes, reading log and notes on each book; they are private to you.
