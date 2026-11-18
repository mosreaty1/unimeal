# Unimeal Admin dashboard (GitHub Pages)

Static app, no build step. Arabic / English, RTL, Thmanyah font.

## Deploy
GitHub repo → Settings → Pages → Source: *Deploy from a branch* → branch + `/docs` folder.

## One-time Firebase console setup
1. Authentication → enable **Email/Password**, add your admin user.
2. Authentication → Settings → **Authorized domains** → add `<your-user>.github.io`.
3. Firestore Database → create it, then publish `firestore.rules` (Rules tab).
4. Put the admin email in `docs/config.js` (`adminEmails`) and in the rules.
5. Open the site, sign in, Settings → **Load demo data**.

Run locally: `cd docs && python3 -m http.server 8080`
