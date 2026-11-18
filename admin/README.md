# Unimeal Admin dashboard

Static web app (no build step) for Firebase project `unimeal-d2940`.
Arabic / English, RTL, Thmanyah font.

Manages: universities, cafeterias, menu items (with availability), orders
(status, filters, CSV export), students, demo data.

## Run locally
    cd admin && python3 -m http.server 8080   # open http://localhost:8080

## Deploy (Firebase Hosting)
    npm i -g firebase-tools && firebase login
    cd admin && firebase deploy --only hosting,firestore --project unimeal-d2940

## One-time Firebase console setup
1. Build → Authentication → enable **Email/Password**, add an admin user.
2. Build → Firestore Database → create the database.
3. Put the admin email in `admin/config.js` (`adminEmails`) and in `../firestore.rules`, then publish the rules.
4. Sign in → Settings → **Load demo data**.
