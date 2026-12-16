eBuy.in COMPLETE ONLINE STORE - QUICK SETUP
===========================================

FILES
- index.html: Storefront
- style.css: Blue/white responsive design
- app.js: Products, cart, login, COD checkout, orders, admin
- config.js: Supabase public project settings
- setup.sql: Database tables, trigger and Row Level Security policies

STEP 1 - SUPABASE
1. Open your Supabase project.
2. Go to SQL Editor -> New query.
3. Paste all contents of setup.sql and click Run.
4. Go to Project Settings -> API.
5. Copy Project URL and Publishable key (or legacy anon key).
6. Open config.js and replace both PASTE_... values.
   Do NOT use service_role or secret key in browser code.

STEP 2 - GITHUB (ANDROID)
1. Open your existing repository.
2. Upload these five files to the repository root (same level as index.html).
3. If GitHub asks, commit the changes to your main branch.
4. Open Settings -> Pages. For a static demo/test deployment choose Deploy from a branch,
   branch main, folder /(root), then Save. For a commercial store, use hosting whose
   terms permit ecommerce; GitHub Pages is not intended as free commercial ecommerce hosting.
5. Wait for deployment and open the published URL.

STEP 3 - CREATE ADMIN
1. Open your store URL and sign up using your own email.
2. In Supabase Dashboard -> Authentication -> Users, copy that user's UUID.
3. In SQL Editor run:
   update public.profiles set role='admin' where id='PASTE_USER_UUID_HERE';
4. Log out and log in again. Account menu now shows Admin dashboard.
5. Add products with publicly accessible image URLs.

IMPORTANT
- Only Cash on Delivery is enabled in this starter.
- No payment gateway, shipping integration, tax invoices, returns workflow or image upload is
  configured yet.
- Before taking real orders, test signup/login, product visibility, placing orders and admin
  access with test accounts.
- The anon/publishable key is designed for browser use only when Row Level Security is enabled.
- Never put Supabase service_role / secret key in config.js or GitHub.
- If a Supabase secret/service_role key was ever pasted publicly, rotate it immediately.
