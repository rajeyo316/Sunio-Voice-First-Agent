# SuniO — Voice-First Multilingual Personal Life & Finance Assistant

SuniO ("Say It. Sunio Reminds You When It Matters.") is a full-stack, voice-first personal assistant and life ledger built with React, TypeScript, Express, WebSockets, and SQLite. Users can speak naturally in English, Hindi, Hinglish, Bengali, Telugu, or Kannada—or type commands and upload receipts, shopping lists, or notices (PDF/JPG/PNG/WEBP)—to capture expenses, reminders, grocery items, money lent/repaid, and thoughts with a review-and-confirm workflow before saving.

## Hackathon Submission

- **YouTube Product Walkthrough:** https://youtu.be/dGLScCdCPnI
- **Pitch Deck:** [`Team SuniO Pitch Deck.pdf`](./Team%20SuniO%20Pitch%20Deck.pdf)
- **Deployed Application:** https://sunio-voice-first-agent.vercel.app/
- **Public GitHub Repository:** https://github.com/rajeyo316/SuniO

---

## Problem & Solution

- **Problem:** Everyday personal tracking—small cash/UPI expenses, informal loans ("money lent"), quick grocery items, scattered reminders, and paper/PDF receipts—is fragmented across multiple apps and usually requires tedious manual form entry in English.
- **Solution:** SuniO provides a unified voice-first conversational workspace with:
  - **Tap to Speak (Gemini):** Records voice commands, transcribes speech, extracts multi-intent structured actions, and presents an editable action preview before committing to SQLite.
  - **Speak with Agent (ElevenLabs):** Real-time two-way conversational voice agent powered by ElevenLabs Conversational AI, routed into SuniO's shared validation and database action pipeline with turn deduplication.
  - **Live Talk (WebSockets):** Bidirectional audio/text streaming over WebSockets (`/ws/live-talk`) in Node server deployments.
  - **Document Extraction:** Single-pass multimodal Gemini analysis for PDFs and images (receipts, grocery lists, notices) with durable background job tracking.
  - **Offline/Deterministic Fallback:** Built-in deterministic parser (`server/deterministicParser.ts`) handles common commands even when optional external AI API keys are omitted.

---

## Implemented Features

- **Conversational Assistant & Multi-Action Parsing:** Supports single or compound commands (e.g., logging an expense, adding groceries, and setting a reminder in one sentence) across 6 languages (`English`, `Hindi`, `Hinglish`, `Bengali`, `Telugu`, `Kannada`), plus conversational follow-ups, corrections, and live math calculation (`src/lib/liveCalculator.ts`).
- **Action Review & Confirmation Workflow:** Parsed intents and document extractions generate reviewable drafts (`pending` → `confirm` / `edit` / `discard`) before writing records.
- **Structured Life Views:** Dedicated workspaces for **Expenses** (categories, totals, unit/price resolution), **Reminders** (scheduling, Web Push + in-app alert polling), **Grocery** (quantities, units, completion toggles), **Money Lent** (pending vs. repaid tracking), **Thoughts**, **Inbox**, and **Settings**.
- **Document Upload & Background Jobs:** Multipart uploads (`multer`, PDF/JPG/PNG/WEBP) via `/api/jobs/documents` with async worker polling in Node runtime and synchronous execution in Vercel serverless runtime.
- **Learning Memory & Knowledge Base:** Stores user corrections (`learningMemory.ts`) and intent patterns in a dedicated SQLite knowledge database (`sunio_intent_knowledge_v2.db`).
- **PWA Support:** Web App Manifest (`public/site.webmanifest`) and Service Worker (`public/sw.js`) for installability and Web Push notifications.
- **WhatsApp Webhook Integration:** Cloud API webhook endpoints (`/api/whatsapp/webhook`, `/api/whatsapp/status`) for inbound text and voice notes.

---

## Technology Stack

- **Frontend:** React 19, TypeScript, Vite 8, Tailwind CSS v4, Motion, Lucide React, Hugeicons, `@elevenlabs/react`
- **Backend:** Node.js 22 LTS, Express 4, `ws` (WebSocket server), `multer`, `web-push`, `dotenv`
- **AI & Voice:** `@google/genai` (Gemini API + Live API), ElevenLabs Conversational AI (`@elevenlabs/react` + signed session endpoint)
- **Database:** SQLite via `better-sqlite3` (`WAL` journal mode, `foreign_keys = ON`)
- **Tooling & Deployment:** Bun lockfile (`bun.lock`), `esbuild` (`dist-server/server.mjs`), Docker & Docker Compose, Vercel serverless adapter (`api/index.ts`, `vercel.json`)

---

## Architecture Overview

```text
┌──────────────────────────────────────────────────────────────────────┐
│ React 19 + Vite SPA (dist/)                                          │
│  • Tap to Speak (Gemini)   • Speak with Agent (@elevenlabs/react)    │
│  • Live Talk (WebSocket)   • Document Upload & Review UI             │
│  • Expenses / Reminders / Grocery / Money Lent / Thoughts / Settings │
└───────────────────────────────┬──────────────────────────────────────┘
                                │ HTTP (/api/*) + WS (/ws/live-talk)
┌───────────────────────────────▼──────────────────────────────────────┐
│ Express + WebSocket Server (server.ts, binds 0.0.0.0:3000)           │
│  • Action Engine & Deterministic Parser (server/actionEngine.ts)     │
│  • Gemini Intelligence & Extraction (server/conversationIntelligence)│
│  • ElevenLabs Signed Session Proxy (server/elevenlabs.ts)            │
│  • Background Job Worker & Reminder Scheduler (Node runtime)         │
│  • WhatsApp Webhook & Web Push Dispatcher                            │
└──────────────┬───────────────────────────────────┬───────────────────┘
               │                                   │
┌──────────────▼───────────────┐   ┌───────────────▼───────────────────┐
│ SQLite Primary DB            │   │ SQLite Intent Knowledge DB        │
│ SUNIO_DB_PATH                │   │ SUNIO_KNOWLEDGE_DB_PATH           │
│ (/app/data/sunio.db)         │   │ (/app/data/sunio_intent_knowledge  │
│ + uploads (/app/data/uploads)│   │  _v2.db)                          │
└──────────────────────────────┘   └───────────────────────────────────┘
```

- **Docker / Node Server Mode (`NODE_ENV=production`):** `node server.ts` serves the built SPA from `dist/`, exposes `/api/*` and `/ws/live-talk` on `0.0.0.0:3000`, runs in-process reminder and document job workers, and persists SQLite data directly to disk.
- **Vercel Serverless Mode (`api/index.ts`):** Wraps `createApp()` from `dist-server/server.mjs`, executes document jobs synchronously within the request, disables WebSockets, and optionally synchronizes SQLite snapshots via Upstash/Vercel KV + signed state cookies.

---

## Docker Compose Startup (Fresh Clone)

### Prerequisites

- Docker Engine and Docker Compose (`docker compose`)

### Start the Application

```bash
docker compose up
```

To run in the background or force a rebuild after editing files:

```bash
docker compose up -d
# or
docker compose up --build -d
```

- On a fresh clone, `docker compose up` automatically builds the `node:22-bookworm-slim` image, compiles the Vite frontend and TypeScript bundle, installs production dependencies from `bun.lock`, and starts the server on port `3000`.
- **No API keys are required to start the container.** Without AI keys, the UI, deterministic command parser, CRUD workflows, and SQLite persistence operate normally; AI/voice endpoints report unconfigured status (`503` when invoked) without crashing the server.
- To enable Gemini, ElevenLabs, WhatsApp, or custom settings, copy `.env.example` to `.env` before starting:

```bash
cp .env.example .env
docker compose up -d
```

---

## Port & Healthcheck

- **Application URL:** `http://localhost:3000`
- **Listen Address:** `0.0.0.0:3000` (configurable via `PORT`)
- **Healthcheck Endpoint:** `GET /api/health`
  - Returns HTTP `200` JSON including `ok`, `runtime` (`node-server` in Docker), `websocketSupported`, `dbPersistence`, `sqliteStorage`, `persistentStorageConfigured`, `geminiConfigured`, `elevenLabsConfigured`, and `timestamp`.
  - Both `Dockerfile` and `docker-compose.yml` configure a `30s` Node `fetch` healthcheck against `http://127.0.0.1:3000/api/health`.

---

## Environment Variables

### Required vs. Optional Summary

| Category | Required to Start App? | Variables |
| --- | --- | --- |
| Core Server & Storage | Optional (sensible defaults set in Docker) | `NODE_ENV`, `PORT`, `SUNIO_DB_PATH`, `SUNIO_KNOWLEDGE_DB_PATH` |
| Gemini AI & Document Extraction | Optional (required for Gemini AI features) | `GEMINI_API_KEY` (or `GOOGLE_GEMINI_API_KEY` / `GOOGLE_API_KEY`), `SUNIO_*_MODEL` |
| ElevenLabs Voice Agent | Optional (required for Speak with Agent) | `ELEVENLABS_API_KEY`, `ELEVENLABS_AGENT_ID`, `ELEVENLABS_VOICE_ID` |
| Web Push Notifications | Optional (keys auto-generated in SQLite if unset) | `VAPID_PUBLIC_KEY`, `VAPID_PRIVATE_KEY`, `VAPID_SUBJECT` |
| WhatsApp Webhook | Optional (required for Meta Cloud API webhook) | `WHATSAPP_VERIFY_TOKEN`, `WHATSAPP_ACCESS_TOKEN`, `WHATSAPP_PHONE_NUMBER_ID`, `WHATSAPP_APP_SECRET` |
| Uploads & Live Talk | Optional | `SUNIO_MAX_UPLOAD_FILES`, `SUNIO_MAX_UPLOAD_MB`, `SUNIO_LIVE_PROVIDER` |
| Vercel Serverless Sync & Cron | Optional (Vercel serverless only) | `CRON_SECRET`, `SUNIO_STATE_SECRET`, `KV_REST_API_URL`, `KV_REST_API_TOKEN`, `UPSTASH_REDIS_REST_URL`, `UPSTASH_REDIS_REST_TOKEN` |

### Complete Environment Variable Reference

| Variable | Required | Default / Docker Value | Purpose |
| --- | --- | --- | --- |
| `NODE_ENV` | No | `production` (Docker) | Serves built `dist/` static frontend instead of Vite dev middleware |
| `PORT` | No | `3000` | HTTP and WebSocket listen port on `0.0.0.0` |
| `SUNIO_DB_PATH` | No | `/app/data/sunio.db` (Docker) / `./sunio.db` | Primary SQLite database file path |
| `SUNIO_KNOWLEDGE_DB_PATH` | No | `/app/data/sunio_intent_knowledge_v2.db` (Docker) | Intent knowledge SQLite database path |
| `GEMINI_API_KEY` | Optional | Unset | Primary server-side API key for `@google/genai` |
| `GOOGLE_GEMINI_API_KEY` | Optional | Unset | Fallback environment variable checked for Gemini API key |
| `GOOGLE_API_KEY` | Optional | Unset | Secondary fallback environment variable checked for Gemini API key |
| `SUNIO_INTENT_MODEL` | Optional | `gemini-4-hydrogen` (`gemini-2.5-flash` on serverless) | Overrides Gemini model used for intent detection |
| `SUNIO_DOCUMENT_MODEL` | Optional | `gemini-3.1-flash-lite` (`gemini-2.5-flash` on serverless) | Overrides Gemini model used for PDF/image document extraction |
| `SUNIO_TRANSCRIBE_MODEL` | Optional | `gemini-3.5-transcribe` (`gemini-2.5-flash` on serverless) | Overrides Gemini model used for voice audio transcription |
| `SUNIO_LIVE_PROVIDER` | Optional | `gemini-live` | Live Talk WebSocket provider identifier |
| `SUNIO_LIVE_MODEL` | Optional | `gemini-3.8-live` | Gemini Live Talk model alias (`server/liveTalk.ts`) |
| `SUNIO_TRANSCRIBE_LIVE_MODEL` | Optional | `gemini-3.5-transcribe-live` | Live Talk transcription model alias (`server/liveTalk.ts`) |
| `ELEVENLABS_API_KEY` | Optional | Unset | Server-side ElevenLabs API key used to mint signed session URLs/tokens |
| `ELEVENLABS_AGENT_ID` | Optional | Unset | ElevenLabs Conversational AI Agent ID |
| `ELEVENLABS_VOICE_ID` | Optional | `P1bg08DkjqiVEzOn76yG` | ElevenLabs voice ID returned by `/api/elevenlabs/session` and `/api/elevenlabs/status` |
| `SUNIO_MAX_UPLOAD_FILES` | Optional | `5` (capped at `10`) | Maximum files per document analysis request |
| `SUNIO_MAX_UPLOAD_MB` | Optional | `10` (capped at `50`; `4` MB total cap on Vercel serverless) | Maximum size per uploaded file in MB |
| `VAPID_PUBLIC_KEY` | Optional | Auto-generated in SQLite | Public VAPID key for Web Push subscriptions |
| `VAPID_PRIVATE_KEY` | Optional | Auto-generated in SQLite | Private VAPID key for Web Push delivery |
| `VAPID_SUBJECT` | Optional | `mailto:notifications@sunio.local` | VAPID contact URI (`mailto:` or `https://`) |
| `WHATSAPP_VERIFY_TOKEN` | Optional | Unset | Meta webhook verification token (`GET /api/whatsapp/webhook`) |
| `WHATSAPP_ACCESS_TOKEN` | Optional | Unset | Meta Graph API bearer token for downloading voice media and replying |
| `WHATSAPP_PHONE_NUMBER_ID` | Optional | Unset | WhatsApp Business phone number ID for outbound replies |
| `WHATSAPP_APP_SECRET` | Optional | Unset | Meta App Secret for `x-hub-signature-256` HMAC verification (required in production) |
| `CRON_SECRET` | Optional | Unset | Bearer token required for `GET /api/cron/reminders` in serverless mode |
| `SUNIO_STATE_SECRET` | Optional | Unset | HMAC secret for signing serverless fallback state cookies |
| `KV_REST_API_URL` | Optional | Unset | Vercel KV REST endpoint for serverless SQLite snapshot persistence |
| `KV_REST_API_TOKEN` | Optional | Unset | Vercel KV REST bearer token |
| `UPSTASH_REDIS_REST_URL` | Optional | Unset | Alternative Upstash Redis REST URL for serverless persistence |
| `UPSTASH_REDIS_REST_TOKEN` | Optional | Unset | Alternative Upstash Redis REST token |

All secrets remain strictly server-side; the frontend checks readiness via `/api/ai/status`, `/api/elevenlabs/status`, and `/api/whatsapp/status`.

---

## Integration Details

### Gemini Integration
- Implemented server-side in `server/conversationIntelligence.ts`, `server/actionEngine.ts`, and `server/liveTalk.ts` using `@google/genai`.
- Powers audio transcription (`/api/assistant/transcribe`), natural-language intent detection (`/api/assistant/process`), PDF/image document extraction (`/api/jobs/documents`), and bidirectional WebSocket Live Talk (`/ws/live-talk`).
- Readiness endpoint: `GET /api/ai/status` (returns boolean `configured` and active model names without exposing keys).

### ElevenLabs Integration
- Implemented server-side in `server/elevenlabs.ts` and client-side in `src/components/HomeAssistant.tsx` via `@elevenlabs/react`.
- `POST /api/elevenlabs/session` (and `/api/elevenlabs/signed-url`) validates `ELEVENLABS_API_KEY` + `ELEVENLABS_AGENT_ID`, requests a signed URL / conversation token from ElevenLabs, and pre-warms/caches sessions in Node runtime (`180s` TTL).
- Agent tool calls and finalized user speech transcripts route through `POST /api/elevenlabs/tool` → `executeElevenLabsToolCommand()` so ElevenLabs shares the exact same business logic, validation, and deduplication as Gemini Tap to Speak.
- Readiness endpoint: `GET /api/elevenlabs/status`.

### WhatsApp Integration Status
- Implemented in `server/whatsapp.ts` and exposed at `GET/POST /api/whatsapp/webhook` and `GET /api/whatsapp/status`.
- Supports Meta webhook verification (`hub.mode=subscribe`), `x-hub-signature-256` HMAC validation (`WHATSAPP_APP_SECRET` required in production), deduplication via `whatsapp_events`, inbound text messages, and inbound voice notes downloaded via Meta Graph API (`v21.0`) and transcribed via Gemini before executing `processAssistantCommand`.
- **Status:** Code-complete webhook backend; requires a publicly reachable HTTPS endpoint and Meta WhatsApp Cloud API credentials (`WHATSAPP_VERIFY_TOKEN`, `WHATSAPP_ACCESS_TOKEN`, `WHATSAPP_PHONE_NUMBER_ID`, `WHATSAPP_APP_SECRET`) to receive live messages.

---

## Database & Persistence Details

- SuniO stores application records (`expenses`, `reminders`, `groceries`, `money_lent`, `thoughts`, `conversations`, `messages`, `background_jobs`, `learning_memory`, `push_subscriptions`, `push_vapid_keys`, `whatsapp_events`, `inbox_events`) in SQLite (`sunio.db`) and intent pattern data in `sunio_intent_knowledge_v2.db`.
- Both databases run in `WAL` mode (creating `-wal` and `-shm` sidecar files alongside the `.db` file).
- In Docker Compose, the named volume `sunio_data` is mounted at `/app/data` with:
  - `SUNIO_DB_PATH=/app/data/sunio.db`
  - `SUNIO_KNOWLEDGE_DB_PATH=/app/data/sunio_intent_knowledge_v2.db`
  - Uploaded attachments stored under `/app/data/uploads`
- This ensures all SQLite records, sidecar logs, auto-generated VAPID keys, and uploaded documents persist across container restarts and recreations.

---

## Contributors

- **Rajeyo Haldar** — Co-Founder
- **Shivangi Sharma** — Co-Founder

---

## Known Limitations

- **AI/Voice Features Require Credentials:** Without `GEMINI_API_KEY`, Gemini transcription, LLM intent extraction, Live Talk, and PDF/image document analysis return configuration errors (`503`), falling back to the deterministic text parser only for supported local patterns. ElevenLabs Speak with Agent requires both `ELEVENLABS_API_KEY` and `ELEVENLABS_AGENT_ID`.
- **Vercel Serverless vs. Docker Runtime:** On Vercel serverless, WebSockets (`/ws/live-talk`) are disabled (`websocketSupported: false`), uploads are capped around ~4.2 MB due to platform payload limits, and SQLite runs in `/tmp` unless Upstash/Vercel KV is configured. Use Docker / Node server mode for full WebSocket Live Talk and native disk SQLite persistence.
- **WhatsApp Outbound/Inbound Delivery:** Requires external Meta Developer configuration and a public HTTPS webhook URL (localhost Docker containers require a tunnel such as ngrok or Cloudflare Tunnel to receive Meta webhooks).
