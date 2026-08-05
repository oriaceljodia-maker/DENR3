# 🌱 DENR Talipan — Seed Inventory System v2.0

Web-based seed inventory management system for **DENR Talipan, Pagbilao, Quezon** — built with **Supabase** (database + auth) and hosted on **Netlify**.

---

## 📁 Project Files

```
DENR_SeedInventory/
├── index.html            ← Sign In (Admin / Personnel)
├── admin.html            ← Admin Dashboard
├── personnel.html        ← Personnel Portal
├── netlify.toml          ← Netlify hosting config
├── supabase_setup.sql    ← Run once in Supabase SQL Editor
└── README.md             ← This file
```

---

## ⚡ Quick Start (2 steps)

### Step 1 — Set up Supabase
### Step 2 — Deploy to Netlify

Full details below.

---

## 🗄️ STEP 1 — Supabase Setup

### 1A. Create a Supabase Project
1. Go to [https://supabase.com](https://supabase.com) → **Start your project**
2. Sign in with GitHub
3. Click **New project**
4. Fill in:
   - **Name:** `denr-talipan-sis`
   - **Database Password:** (save this somewhere safe)
   - **Region:** `Southeast Asia (Singapore)` — closest to Philippines
5. Click **Create new project** and wait ~2 minutes

---

### 1B. Run the SQL Schema
1. In your Supabase project, go to **SQL Editor** (left sidebar)
2. Click **New query**
3. Open `supabase_setup.sql` from this folder
4. Copy the entire contents and paste into the SQL Editor
5. Click **Run** (green button)

This creates all tables, security policies, enables realtime, and inserts sample seed data.

---

### 1C. Enable Email Auth
1. Go to **Authentication → Providers**
2. Make sure **Email** is enabled (it is by default)
3. Under **Authentication → Settings**, turn OFF **"Confirm email"** so accounts can sign in immediately without email verification (required — this system uses internal, non-deliverable addresses like `username@denrtalipan.sis`)

---

### 1D. Create Your First Admin Account (one-time, manual)
There is **no self-registration** in this system. Every account — admin or personnel — is created from inside the app by an existing admin (**Admin → Accounts → Create Account**). But the very first admin has to be created by hand, once:

1. Go to **Authentication → Users → Add user**
2. Create one user:
   - Email: `admin1@denrtalipan.sis` | Password: *(choose your own strong password)*
3. After creating, click the user to copy their **UUID**
4. Go back to **SQL Editor** → New query, then run (replacing the UUID):

```sql
INSERT INTO public.users (id, username, role, display_name, created_by)
VALUES
  ('PASTE_ADMIN1_UUID_HERE', 'admin1', 'admin', 'Administrator 1', 'bootstrap');
```

`must_change_password` defaults to `true`, so this bootstrap admin will be prompted to set a real password the first time they sign in. From that point on, **all further admin and personnel accounts are created inside the app** — no more manual SQL or dashboard steps needed.

---

### 1E. Get Your API Keys
1. Go to **Project Settings** (gear icon) → **API**
2. Copy:
   - **Project URL** → looks like `https://abcdefgh.supabase.co`
   - **anon public key** → long string starting with `eyJ...`

---

### 1F. Paste Keys Into HTML Files
Open each of the 3 HTML files in VS Code and find this block (search `Ctrl+Shift+F` for `YOUR_PROJECT_ID`):

```javascript
const SUPABASE_URL  = 'https://YOUR_PROJECT_ID.supabase.co';
const SUPABASE_ANON = 'YOUR_ANON_PUBLIC_KEY';
```

Replace with your actual values. You need to do this in **3 files**:
- `index.html`
- `admin.html`
- `personnel.html`

**Example:**
```javascript
const SUPABASE_URL  = 'https://abcdefghijkl.supabase.co';
const SUPABASE_ANON = 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...';
```

---

## 🌐 STEP 2 — Deploy to Netlify

### Option A — Drag & Drop (Easiest, no account needed)
1. Go to [https://app.netlify.com/drop](https://app.netlify.com/drop)
2. Drag and drop the entire `DENR_SeedInventory` folder onto the page
3. Netlify gives you a live URL instantly (e.g., `https://random-name-123.netlify.app`)
4. Click **Site settings → Change site name** to rename it (e.g., `denr-talipan-sis`)

---

### Option B — GitHub + Netlify (Recommended for updates)
1. Push the folder to a GitHub repository:
   ```bash
   git init
   git add .
   git commit -m "Initial DENR Talipan SIS deploy"
   git remote add origin https://github.com/YOUR_USERNAME/denr-sis.git
   git push -u origin main
   ```
2. Go to [https://app.netlify.com](https://app.netlify.com) → **Add new site → Import an existing project**
3. Connect GitHub → Select your repo
4. Build settings (leave blank — no build needed for HTML):
   - **Build command:** *(leave empty)*
   - **Publish directory:** `.`
5. Click **Deploy site**
6. Every `git push` auto-deploys to Netlify

---

### Option C — Netlify CLI
```bash
npm install -g netlify-cli
cd DENR_SeedInventory
netlify deploy --prod
```

---

## 🔐 Role-Based Access

| Feature                    | Admin | Personnel |
|----------------------------|:-----:|:---------:|
| Dashboard overview         | ✅    | ✅        |
| View seed inventory        | ✅    | ✅ (cards)|
| Add / Edit / Delete seeds  | ✅    | ❌        |
| Adjust stock               | ✅    | ❌        |
| Submit seed requests       | ❌    | ✅        |
| Approve / Reject requests  | ✅    | ❌        |
| Reports (Excel / PDF)      | ✅    | ❌        |
| Login trails               | ✅    | ❌        |
| Create accounts (admin/personnel) | ✅ | ❌  |
| Force a password reset     | ✅    | ❌        |
| Profile management         | ✅    | ✅        |

---

## 🗃️ Supabase Database Tables

| Table | Purpose |
|---|---|
| `users` | User profiles (linked to Supabase Auth UUID) — includes `role` and `must_change_password` |
| `seeds` | Seed inventory — name, stock, image, description |
| `requests` | Seed requests from personnel — status, notes, approval |
| `login_trail` | Login history — username, role, timestamp |
| `audit_logs` | Admin actions — add/edit/delete seed, approve/reject |

---

## ✨ Features

### 🔑 Login Page (`index.html`)
- Professional DENR-branded split-screen sign-in page, with separate **Administrator** / **Personnel** tabs
- Supabase Auth login (username → email alias: `username@denrtalipan.sis`)
- **No self-registration** — accounts are only ever created by an admin from inside the app
- **Forced password change** — any account with `must_change_password = true` (every new account, and any account an admin force-resets) must set its own new password immediately after signing in, before it can reach the dashboard

### 🛡️ Admin Portal (`admin.html`)
- **Dashboard** — 4 stat cards + top requested seed + bar chart (Chart.js) + audit trail
- **Seeds** — Full Firestore-style CRUD via Supabase: add with image, edit, adjust stock, delete; real-time `onSnapshot`-equivalent via Supabase Realtime
- **Approve Requests** — Review pending/all requests; approve deducts stock automatically; reject with notes
- **Reports** — Analytics + Excel export (SheetJS) + PDF export (jsPDF + AutoTable) + Print
- **Login Trails** — Full login history from `login_trail` Supabase table; clearable
- **Accounts** — Create new admin or personnel accounts (username, display name, department, temporary password); every new account is created with `must_change_password = true`; admins can also force any existing account to set a new password on its next login
- **Users** — Admin's own profile: photo upload (localStorage), name, email, dept, phone

### 👷 Personnel Portal (`personnel.html`)
- **Dashboard** — Stats + recent requests table + quick request form
- **Available Seeds** — Live card grid with search, stock badge, one-click request modal
- **My Requests** — Full history table with admin response column; real-time updates
- **Profile** — Photo upload + personal info saved locally

---

## 🛠️ Tech Stack

| Technology | Purpose |
|---|---|
| **Supabase Auth** | Email/password authentication |
| **Supabase Postgres** | Database for seeds, requests, users |
| **Supabase Realtime** | Live data updates without page refresh |
| **Netlify** | Static hosting + redirect rules + security headers |
| **Bootstrap 5.3** | Layout, modals, responsive grid |
| **Chart.js** | Bar chart for seed demand visualization |
| **jsPDF + AutoTable** | PDF report export |
| **SheetJS (xlsx)** | Excel report export |
| **Font Awesome 6** | Icons |
| **Google Fonts (Inter)** | Typography |

---

## 🔧 Troubleshooting

| Problem | Fix |
|---|---|
| Login says "Invalid username or password" | Make sure Supabase Auth user exists with `username@denrtalipan.sis` format. Check Authentication → Users in Supabase. |
| Seeds not loading | Check Supabase URL and anon key in all 3 HTML files. Open browser console (F12) for errors. |
| Realtime not updating | Make sure you ran `ALTER PUBLICATION supabase_realtime ADD TABLE public.seeds;` from the SQL file. |
| "Row level security" error | Make sure you ran the full SQL including `CREATE POLICY` statements. |
| Images not showing after refresh | Images are stored as base64 in the `image` column — if the column is very large, consider Supabase Storage instead for production. |
| Netlify shows blank page | Make sure `netlify.toml` is in the root of the deployed folder. |
| Admin login redirects to personnel | Make sure the `users` table has `role = 'admin'` for your admin UUID. |
| "Account could not be created" when creating an account in Admin → Accounts | Make sure **Confirm email** is turned OFF under Authentication → Settings (see step 1C) — otherwise `signUp` won't return a usable session/user. |
| New account stuck on "Set a new password" screen | This is expected — every account created in Admin → Accounts (and any account an admin force-resets) must set its own password on first login before it can continue. |
| Accounts page is empty / only shows my own account | Make sure you ran the full updated SQL, including the `is_admin()` function and the `users_select_own_or_admin` / `users_insert_own_or_admin` / `users_update_own_or_admin` policies. |

---

## 🚀 Going to Production (Optional Improvements)

- **Supabase Storage** — Move seed images from base64 to Supabase Storage buckets for faster loading
- **Netlify Forms** — Add a contact/feedback form
- **Custom Domain** — In Netlify → Domain settings → Add custom domain (e.g., `sis.denrtalipan.gov.ph`)
- **Email Notifications** — Use Supabase Edge Functions to email admin when a new request is submitted
- **Stronger RLS** — Add a `role` claim to the JWT via Supabase Auth so the database itself enforces admin-only writes

---

*DENR Talipan Seed Inventory System v2.0 — Powered by Supabase + Netlify*
