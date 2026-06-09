# Setup Guide

Complete setup instructions for the Aesthetic Clinic Management System.

## Prerequisites

- Google account (for Sheets)
- GitHub account
- [Supabase](https://supabase.com) account (free tier)
- [n8n](https://n8n.io) instance (self-hosted or cloud)
- [Anthropic API key](https://console.anthropic.com) (for WhatsApp bot)
- WhatsApp Business API access (Meta Business Manager)

---

## Option A — Google Sheets Only

The simplest setup. No code required.

### Step 1: Copy the Templates

1. Open the [Consultorio template](#) → File → Make a copy → save to your Drive
2. Open the [Lista de Precios template](#) → File → Make a copy → save to your Drive
3. Note the URL of your Lista de Precios copy (you'll need the spreadsheet ID)

### Step 2: Connect the Sheets

1. In your Consultorio copy, go to the `CALCULADORA` tab
2. You'll see an `#REF!` error — this is expected
3. Click on the formula bar — it shows `=IMPORTRANGE("...", "INSUMOS!A:Z")`
4. Replace the URL with your Lista de Precios URL
5. A popup will appear asking to allow access — click **Allow access**
6. The error should resolve within a few seconds

### Step 3: Configure Your Clinic

In **Lista de Precios → CONFIGURACIÓN** tab, update:

| Cell | Field | Example |
|------|-------|---------|
| B2 | Monthly inflation rate (%) | `3.5` |
| B3 | USD/ARS exchange rate | `1250` |
| B5 | Mercado Pago fee (%) | `4.5` |
| B6 | Debit card fee (%) | `1.2` |
| B7 | Credit card fee (%) | `8.0` |
| B10 | Monthly rent (ARS) | `500000` |
| B11 | Monthly staff cost (ARS) | `1200000` |
| B12 | Monthly utilities (ARS) | `150000` |
| B15 | Target margin (%) | `60` |

### Step 4: Add Your Treatments

In **Lista de Precios → INSUMOS** tab:
- Add each consumable with name, brand, unit cost, and unit
- The treatment cost calculator will use these automatically

In **Lista de Precios → TRATAMIENTOS** tab:
- Add each treatment
- Link consumables used (the recipe)
- The system auto-calculates cost, margin, and recommended price

---

## Option B — Full Stack

### Step 1: Clone and configure

```bash
git clone https://github.com/YOUR_USERNAME/consultorio-estetica-template
cd consultorio-estetica-template
cp .env.example .env
```

Edit `.env`:
```env
# Supabase
SUPABASE_URL=https://YOUR_PROJECT.supabase.co
SUPABASE_ANON_KEY=eyJ...
SUPABASE_SERVICE_KEY=eyJ...

# WhatsApp Business API
WHATSAPP_PHONE_ID=123456789
WHATSAPP_TOKEN=EAAx...
ADMIN_WHATSAPP=5491112345678

# Anthropic
CLAUDE_API_KEY=sk-ant-...
CLAUDE_MODEL=claude-haiku-4-5-20251001

# Optional: Google Calendar
GOOGLE_CALENDAR_ID=primary
GOOGLE_SERVICE_ACCOUNT_EMAIL=...
GOOGLE_PRIVATE_KEY=...
```

### Step 2: Set up Supabase

```bash
# Install Supabase CLI
npm install -g supabase

# Login
supabase login

# Initialize (if new project)
supabase init

# Run migrations
psql -h db.YOUR_PROJECT.supabase.co -U postgres -f supabase/schema.sql
psql -h db.YOUR_PROJECT.supabase.co -U postgres -f supabase/rls-policies.sql

# Or use Supabase Dashboard > SQL Editor > paste contents of each file
```

### Step 3: Create your first admin user

1. In Supabase Dashboard → Authentication → Users → Invite user
2. After the user registers, run in SQL Editor:
```sql
INSERT INTO staff (user_id, name, role, email)
VALUES (
  (SELECT id FROM auth.users WHERE email = 'your@email.com'),
  'Your Name',
  'admin',
  'your@email.com'
);
```

### Step 4: Import n8n Workflows

1. In n8n, go to **Settings → Import workflow**
2. Import each JSON file from `n8n/workflows/`
3. For each workflow, update the credentials:
   - `supabase-db`: your Supabase database connection string
   - `whatsapp-token`: your WhatsApp Business API token

**n8n PostgreSQL connection string:**
```
postgresql://postgres:[YOUR-PASSWORD]@db.[YOUR-PROJECT].supabase.co:5432/postgres
```

### Step 5: Configure WhatsApp Webhook

1. In your n8n instance, create a **Webhook** node with path `/whatsapp`
2. Copy the webhook URL (e.g., `https://your-n8n.domain.com/webhook/whatsapp`)
3. In Meta Business Manager → WhatsApp → Configuration:
   - Webhook URL: your n8n webhook URL
   - Verify token: any string you choose (set same in n8n)
   - Subscribe to: `messages`

### Step 6: Activate Workflows

In n8n, activate each workflow:
- ✅ `Appointment Reminder 24h`
- ✅ `Patient Reactivation — 90 Days`
- ✅ `Low Stock Alert`

---

## Updating the Pricing Calculator

The pricing engine automatically recalculates margins when you update:
- Exchange rate (USD/ARS) → all USD-linked treatments update
- Inflation rate → used for price adjustment suggestions
- Payment processor fees → net revenue recalculates
- Consumable costs → treatment margins recalculate

**Best practice:** Update `CONFIGURACIÓN` monthly (or whenever exchange rate changes significantly).

---

## Troubleshooting

### IMPORTRANGE shows #REF! error
→ Open the CALCULADORA tab, click the formula, and re-authorize the connection

### n8n workflows not triggering
→ Check that workflows are **Active** (green toggle in n8n dashboard)

### WhatsApp messages not sending
→ Verify WHATSAPP_TOKEN and WHATSAPP_PHONE_ID in your .env / n8n credentials

### Supabase RLS blocking queries
→ Make sure the user has a corresponding row in the `staff` table with the correct role

---

## Support

Open an issue on GitHub or see [docs/architecture.md](architecture.md) for deeper technical documentation.
