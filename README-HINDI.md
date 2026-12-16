# eBuy.in Full-stack starter (Android/GitHub friendly)

## Important
This is a full-stack starter project, not a finished audited marketplace. It includes customer auth, public product listing, seller application/product submission, admin approvals, order records and Razorpay order/signature flow. Before real sales, add stock reservation/decrement in a database transaction, webhook reconciliation, shipping, refunds, tax invoices, seller payouts, rate limits, validation and security review.

## 1. Supabase
1. Keep the existing project and tables; do not delete them.
2. Run `supabase.sql` in Supabase SQL Editor.
3. In Supabase Authentication, enable Email provider.
4. Copy Project URL and Publishable key.
5. Keep the `service_role` / secret key private. Put it only in server `.env`, never in `public/index.html`, GitHub, screenshots or chat.
6. After first account signup, promote your own account to admin manually in SQL Editor:
   `update public.profiles set role='admin' where id=(select id from auth.users where email='YOUR_EMAIL');`
   Only do this for your own verified account.

## 2. Configure the app
1. Create `.env` by copying `.env.example`.
2. Set `SUPABASE_URL`, `SUPABASE_ANON_KEY`, `SUPABASE_SERVICE_ROLE_KEY`.
3. Set Razorpay test credentials first. Do not use live keys until merchant KYC/approval.
4. `npm install`
5. `npm start`
6. Open `http://localhost:3000`.

## 3. Browser-only Android workflow
GitHub Pages cannot run `server.js` or protect secret keys. Upload this project to GitHub, then deploy the Node app to a Node-compatible host that supports environment variables. Do not put `.env` in GitHub. Free hosting terms, sleeping/usage limits and commercial-use rules vary. GitHub Pages is not the backend.

## 4. Configure frontend
In `public/index.html`, replace:
- `https://YOUR_PROJECT_REF.supabase.co` with your Supabase project base URL (without `/rest/v1/`)
- `YOUR_SUPABASE_PUBLISHABLE_KEY` with your `sb_publishable_...` key

## 5. Payment
Razorpay test mode only until configured. Backend creates Razorpay orders and verifies checkout signature. A real production integration must also verify Razorpay webhooks and reconcile payment state server-side. Payment gateway fees and KYC requirements apply.

## 6. Security
- Never expose Supabase secret/service_role or Razorpay secret.
- RLS must remain enabled.
- Admin role must only be assigned manually by trusted project owner.
- This starter does not yet implement seller payouts, stock locking, refunds, shipping labels or production webhook processing.
