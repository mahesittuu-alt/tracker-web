TRACKER WEB — ONLINE MULTI-USER VERSION

This build uses Supabase Auth + Postgres with Row Level Security. It is not ready to be public until you configure a Supabase project and deploy the site.

1) Create a project at https://supabase.com and wait for it to finish provisioning.
2) In Supabase > SQL Editor > New query, paste all of schema.sql and click Run.
3) In Supabase > Authentication > Providers > Email, enable Email provider. Turn OFF email confirmation (the username-only UI uses a private synthetic email address and cannot receive confirmation emails). Keep password minimum length enabled.
4) In Supabase > Project Settings > API, copy Project URL and anon/public key. NEVER use the service_role/secret key in this website.
5) config.js is already filled with the Project URL and publishable key supplied for this project. Keep it in the project root when deploying.
6) Deploy the whole folder to GitHub Pages (repository Settings > Pages > Deploy from branch > main / root) or another static host. Include config.js in the deployed root.
7) Open the public HTTPS URL in a private/incognito window and test Register, Login, Expenses, KhataBook, and statements.

SECURITY NOTES
- Passwords are handled by Supabase Auth; this website never stores plaintext passwords.
- RLS policies in schema.sql ensure users can only read/write rows with their own auth user id.
- Username is mapped internally to username@trackerweb-login.invalid because Supabase's built-in password authentication uses email/password. This is a username-only demo UX; password reset/recovery by email is not available unless a real email-based recovery flow is added.
- Usernames are case-insensitive by lowercasing in the app. The current schema does not reserve usernames in a separate table; do not deploy this publicly for broad signup without adding a unique username registry / server-side username claim flow. For a controlled HOD demonstration, test with a few accounts only.
- Never publish a Supabase service_role key.
