# Retro-gjett

A sprint retrospective played as a guessing game (UI in Norwegian).

1. **Skriv** – everyone picks a username and writes two things that went well and two that could have gone better.
2. **Gjett** – each player gets four statements from the others (two of each kind) and guesses who wrote them. Every statement is guessed by exactly one player.
3. **Avsløring** – reveals the authors, who guessed right, and a score table.
4. **Rapport** – the team fills in common findings and actions. "Kopier til Claude" copies everything so Claude can find themes and post the report to Confluence; "Kopier som Markdown" gives the report on its own.

The app is a single static page (`index.html`) that keeps its data in Supabase.

## Setup (about 10 minutes)

### 1. Create the Supabase project
1. Sign in at [supabase.com](https://supabase.com) and create a new project. Pick an EU region (e.g. Stockholm or Frankfurt).
2. Open **SQL Editor → New query**, paste the whole of [`supabase.sql`](supabase.sql) and click **Run**. It creates three tables, sets the access rules and turns on live updates. It is safe to run again.
3. Open **Project Settings → API** (or the **Connect** button at the top of the project) and copy:
   - the **Project URL**
   - the **anon** / **publishable** key (never the `service_role` / secret key)

### 2. Fill in `config.js`
Replace the two placeholder values in [`config.js`](config.js) with the URL and key from step 3, and commit the change. The anon key is designed to be public; what it can do is limited by the rules in `supabase.sql`.

### 3. Turn on GitHub Pages
In the repository on GitHub: **Settings → Pages → Build and deployment → Source: Deploy from a branch**, choose `main` and `/ (root)`, then **Save**. After a minute the app is at:

`https://fezlex.github.io/Garbage-pile/retro-gjett/`

## Running a retro
- Open the link, choose a username and click **Opprett retro**. You are the host (spilleder).
- Click **Kopier lenke** and share the retro's link with the team.
- When at least three people have submitted, click **Start gjetting**, then **Avslør fasit**, then **Lag rapport**.
- If the host drops out, anyone can click **Ta over som spilleder**.

## Good to know
- **No login.** Anyone with the link can read and write retro data, but nobody can delete it through the app. Don't put anything sensitive in a retro.
- **Identity per browser.** Each browser gets a random player ID. Switching browser or device mid-game makes you a new player.
- **Deleting old retros.** Use Supabase's **Table Editor**; deleting a game also deletes its entries and guesses.
- **Free tier.** Supabase pauses free projects after a period of inactivity. If the app stops loading, open the project in Supabase and click **Restore**.
