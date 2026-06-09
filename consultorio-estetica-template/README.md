# 🏥 Aesthetic Clinic Management System

**Open-source management template for aesthetic medicine clinics in Latin America.**

A production-tested, full-stack management system built for real clinic operations — covering finances, inventory, patients, scheduling, and AI-powered WhatsApp automation. Currently running daily at a clinic in Buenos Aires.

[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)
[![Google Sheets](https://img.shields.io/badge/Google%20Sheets-34A853?logo=google-sheets&logoColor=white)](https://workspace.google.com/products/sheets/)
[![Supabase](https://img.shields.io/badge/Supabase-3ECF8E?logo=supabase&logoColor=white)](https://supabase.com)
[![n8n](https://img.shields.io/badge/n8n-EA4B71?logo=n8n&logoColor=white)](https://n8n.io)
[![Claude API](https://img.shields.io/badge/Claude%20API-7C3AED)](https://anthropic.com)

---

## ✨ What's Included

### 💰 Financial Engine
- Real-time treatment pricing with inflation adjustments
- Multi-currency support (ARS + USD)
- Payment processor fee calculator (Mercado Pago, credit/debit cards, cash)
- Cost-per-treatment calculator with consumable breakdown
- Margin alerts: automatically flags treatments priced below target margin
- Monthly P&L dashboard

### 📦 Inventory Management
- Consumables catalog with cost-per-application
- Stock alerts and reorder point notifications
- Lot tracking for ANMAT (Argentine FDA) compliance
- Consumption tracking per treatment/month

### 👥 Patient Management
- Patient database with treatment history
- Appointment tracking
- Pending deposits (señas) management
- Reactivation tracking for inactive patients

### 📊 Operations Dashboard
- Daily cash flow by account (bank + digital wallets + cash)
- Treatment revenue rankings
- Average ticket tracking
- Monthly comparison charts

### 🤖 WhatsApp AI Assistant
- 24/7 automated patient inquiries via Claude API
- Appointment reminders
- Treatment information and pricing queries
- Handoff to human when needed

### ⚙️ n8n Automation Workflows
- Appointment reminder (24h before via WhatsApp)
- Appointment confirmation flow
- Low stock alerts
- Patient reactivation campaigns (90+ days inactive)
- Google Calendar bidirectional sync

---

## 🏗️ Architecture

```
┌─────────────────────────────────────────────────────┐
│                   FRONTEND LAYER                     │
│  Google Sheets (operational) → React/Vercel (SaaS)  │
└──────────────────────┬──────────────────────────────┘
                       │
┌──────────────────────▼──────────────────────────────┐
│                 AUTOMATION LAYER                     │
│              n8n (self-hosted Docker)                │
│  WhatsApp API │ Google Calendar │ Email │ Webhooks   │
└──────────────────────┬──────────────────────────────┘
                       │
┌──────────────────────▼──────────────────────────────┐
│                  DATABASE LAYER                      │
│           Supabase (PostgreSQL + RLS)                │
│  patients │ appointments │ inventory │ transactions  │
└──────────────────────┬──────────────────────────────┘
                       │
┌──────────────────────▼──────────────────────────────┐
│                    AI LAYER                          │
│      Claude API (Haiku for chat, Sonnet for ops)     │
└─────────────────────────────────────────────────────┘
```

**Infrastructure cost: ~$10–30 USD/month** using free tiers for Supabase, Vercel, and self-hosted n8n.

---

## 📁 Repository Structure

```
consultorio-estetica-template/
├── README.md                    # This file (English)
├── README.es.md                 # Spanish version
│
├── sheets/
│   ├── templates/               # Exportable Google Sheets templates (.xlsx)
│   │   ├── consultorio.xlsx     # Main operations workbook (11 sheets)
│   │   └── lista-precios.xlsx   # Pricing & margin calculator
│   └── scripts/                 # Google Apps Script (bound)
│       ├── sidebar-stock.gs     # Stock replenishment sidebar
│       └── template-setup.gs    # Template initialization script
│
├── supabase/
│   ├── schema.sql               # Complete PostgreSQL schema
│   ├── rls-policies.sql         # Row Level Security policies
│   └── seed-data.sql            # Sample data for testing
│
├── n8n/
│   └── workflows/               # n8n workflow exports (JSON)
│       ├── appointment-reminder.json
│       ├── appointment-confirmation.json
│       ├── low-stock-alert.json
│       ├── patient-reactivation.json
│       └── calendar-sync.json
│
├── whatsapp-bot/
│   ├── system-prompt.md         # Claude API system prompt (ES/EN)
│   └── conversation-flows.md    # Conversation design documentation
│
└── docs/
    ├── setup.md                 # Step-by-step setup guide
    ├── sheets-guide.md          # Google Sheets module documentation
    ├── architecture.md          # Full architecture deep-dive
    ├── financial-engine.md      # Pricing calculator documentation
    └── legal-argentina.md       # ANMAT, Ley 27.706, compliance notes
```

---

## 🚀 Quick Start

### Option A — Google Sheets Only (Simplest, free)

1. Copy the [Consultorio template sheet](#) *(link to Google Sheets template)*
2. Copy the [Lista de Precios template sheet](#)
3. In the Consultorio sheet: open the `CALCULADORA` tab, allow the IMPORTRANGE popup to connect both sheets
4. Update `CONFIGURACIÓN` tab with your clinic's costs and rates
5. Read [sheets-guide.md](docs/sheets-guide.md)

### Option B — Full Stack (Sheets + Supabase + n8n)

```bash
# 1. Clone this repo
git clone https://github.com/YOUR_USERNAME/consultorio-estetica-template
cd consultorio-estetica-template

# 2. Set up Supabase
# Create a project at supabase.com, then:
psql -h your-db-url -U postgres -f supabase/schema.sql
psql -h your-db-url -U postgres -f supabase/rls-policies.sql

# 3. Import n8n workflows
# In your n8n instance: Settings > Import > select files from n8n/workflows/

# 4. Configure environment variables
cp .env.example .env
# Fill in: SUPABASE_URL, SUPABASE_KEY, WHATSAPP_TOKEN, CLAUDE_API_KEY
```

Full instructions: [docs/setup.md](docs/setup.md)

---

## 📋 Google Sheets Modules

The spreadsheet system (`consultorio_estetica`) has 11 interconnected sheets:

| Sheet | Description | Status |
|-------|-------------|--------|
| DASHBOARD | KPIs, revenue rankings, alerts | ✅ Production |
| INGRESOS | Revenue entry with payment method | ✅ Production |
| EGRESOS | Expense tracking by category | ✅ Production |
| FLUJO DE CAJA | Multi-account cash flow | ✅ Production |
| STOCK | Inventory with reorder alerts | ✅ Production |
| PACIENTES | Patient database | ✅ Production |
| LISTA DE PRECIOS | Treatment pricing (via IMPORTRANGE) | ✅ Production |
| SEÑAS PENDIENTES | Pending deposits tracking | ✅ Production |
| SEGUIMIENTO | Follow-up tracking | ✅ Production |
| CONSUMO POR MES | Monthly consumption report | ✅ Production |
| LISTA DE COMPRAS | Auto-generated purchase list | ✅ Production |

**Pricing calculator** (`lista_precios`) — the financial engine:

| Sheet | Description |
|-------|-------------|
| CONFIGURACIÓN | Inflation rate, exchange rate, payment fees, fixed costs, target margins |
| INSUMOS | Consumables catalog with cost-per-application |
| TRATAMIENTOS | Treatment pricing with auto margin calculation |
| DASHBOARD | Break-even, average margin, revenue forecast |
| HISTÓRICO | Month-by-month price history |

---

## 🤖 WhatsApp Bot — Claude API

The assistant handles:
- Treatment information and pricing
- Appointment availability queries
- Post-treatment care instructions
- FAQ (cancellation policy, location, payment methods)
- Intelligent escalation to human staff

**Model strategy:**
- `claude-haiku-4-5` → production bot (cost-optimized, fast)
- `claude-sonnet-4-6` → complex queries and dev work

See full system prompt: [whatsapp-bot/system-prompt.md](whatsapp-bot/system-prompt.md)

---

## 🗄️ Database Schema (Supabase)

Core tables:

```sql
patients           -- Patient records with contact info and history
appointments       -- Scheduling with Google Calendar sync
treatments         -- Treatment catalog with pricing
inventory_items    -- Consumables with stock tracking
inventory_movements -- All stock in/out movements (lot traceability)
transactions       -- Revenue and expense records
clinical_records   -- Electronic health records (append-only, Ley 27.706)
consents           -- Signed informed consent forms
quotes             -- Sales pipeline / budget tracking
staff              -- Team members with roles and commissions
audit_log          -- Full audit trail (required by Argentine law)
```

Row Level Security (RLS) roles: `admin`, `doctor`, `reception`, `finance`

Full schema: [supabase/schema.sql](supabase/schema.sql)

---

## ⚖️ Legal Compliance (Argentina)

- **Ley 27.706** (Electronic Health Records): append-only records, SHA-256 integrity hashes, 10-year retention
- **ANMAT compliance**: lot number + expiry + supplier tracking for all consumables
- **Informed consent**: biometric signature capture (SignaturePad.js), PDF generation with embedded signature
- **Data privacy**: RLS ensures staff only access data within their role

See [docs/legal-argentina.md](docs/legal-argentina.md) for full details.

---

## 🛠️ Tech Stack

| Layer | Technology | Why |
|-------|-----------|-----|
| Spreadsheets | Google Sheets + Apps Script | Zero infra cost, accessible to non-technical staff |
| Database | Supabase (PostgreSQL) | Free tier, built-in auth, RLS, real-time |
| Automation | n8n (self-hosted) | Unlimited executions, open source, WhatsApp nodes |
| AI | Claude API (Anthropic) | Best-in-class instruction following, multilingual |
| Frontend | React + Tailwind + Vercel | Free hosting, fast iteration |
| Messaging | WhatsApp Business API | 90%+ open rates in LATAM |

---

## 🤝 Contributing

Contributions welcome! Especially:

- 🌎 Adaptations for other LATAM countries (Mexico, Colombia, Chile)
- 🔧 Additional n8n workflow templates
- 📊 New financial models (dentistry, physiotherapy, dermatology)
- 🐛 Bug reports and fixes
- 📖 Documentation improvements

Please read [CONTRIBUTING.md](CONTRIBUTING.md) before submitting a PR.

---

## 📄 License

MIT License — free to use, modify, and distribute.

---

## 🙏 Acknowledgments

Built from 3 years of real clinic operations. Inspired by the challenges of running a high-quality aesthetic practice in Argentina — where inflation, multi-currency payments, ANMAT compliance, and WhatsApp-first patient communication are daily realities.

---

*Maintained by [@YOUR_GITHUB](https://github.com/YOUR_GITHUB) — open to issues, PRs, and collaboration.*
