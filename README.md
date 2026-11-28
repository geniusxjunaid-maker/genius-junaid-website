# Genius Junaid website

Static site (index.html) + Supabase backend.

- `index.html`         website (contact form + projects from the database)
- `admin.html`         private admin panel (open /admin.html)
- `site-config.js`     Supabase URL + publishable key (already filled in)
- `supabase-setup.sql` reference copy of the database setup (already applied)

## One-time step left
Create the admin login in Supabase: Authentication > Users > Add user,
email `geniusxjunaid@gmail.com` + a strong password (tick "Auto Confirm User").
Then, in Authentication > Sign In / Providers, turn OFF "Allow new users to sign up".

## Hosting
Any static host works (Netlify, Vercel, Cloudflare Pages, GitHub Pages). Upload this folder as is.
