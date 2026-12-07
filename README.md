# SuniO

## Docker Compose Deployment

### 1. Configure Environment Variables (Optional)

Copy `.env.example` to `.env` and fill in any integrations you want to enable. SuniO starts and serves the UI, deterministic parser, and SQLite database even when optional API keys are omitted.

```bash
cp .env.example .env
```

#### Environment Variables

| Variable | Required | Purpose |
| --- | --- | --- |
| `PORT` | No (default `3000`) | HTTP and WebSocket listen port (`0.0.0.0:${PORT}`) |
| `NODE_ENV` | No (`production` in Docker) | Serves built static frontend from `dist/` in production |
| `SUNIO_DB_PATH` | No (`/app/data/sunio.db` in Docker) | Primary SQLite database file path |
| `SUNIO_KNOWLEDGE_DB_PATH` | No (`/app/data/sunio_intent_knowledge_v2.db` in Docker) | Intent knowledge SQLite database file path |
| `GEMINI_API_KEY` (or `GOOGLE_GEMINI_API_KEY` / `GOOGLE_API_KEY`) | Optional | Gemini intent detection, transcription, live talk, and document extraction |
| `ELEVENLABS_API_KEY`, `ELEVENLABS_AGENT_ID`, `ELEVENLABS_VOICE_ID` | Optional | ElevenLabs Conversational AI voice agent |
| `SUNIO_INTENT_MODEL`, `SUNIO_DOCUMENT_MODEL`, `SUNIO_TRANSCRIBE_MODEL`, `SUNIO_TRANSCRIBE_LIVE_MODEL`, `SUNIO_LIVE_MODEL`, `SUNIO_LIVE_PROVIDER` | Optional | Override default Gemini model aliases and live provider |
| `SUNIO_MAX_UPLOAD_FILES`, `SUNIO_MAX_UPLOAD_MB` | Optional | Upload count and file size limits |
| `VAPID_PUBLIC_KEY`, `VAPID_PRIVATE_KEY`, `VAPID_SUBJECT` | Optional | Web Push notifications (keys are auto-generated and stored in SQLite if unset) |
| `WHATSAPP_VERIFY_TOKEN`, `WHATSAPP_ACCESS_TOKEN`, `WHATSAPP_PHONE_NUMBER_ID`, `WHATSAPP_APP_SECRET` | Optional | WhatsApp Cloud API webhook integration |
| `CRON_SECRET`, `SUNIO_STATE_SECRET` | Optional | Vercel cron auth and signed serverless state cookies |
| `KV_REST_API_URL`, `KV_REST_API_TOKEN`, `UPSTASH_REDIS_REST_URL`, `UPSTASH_REDIS_REST_TOKEN` | Optional | Remote Redis/KV state sync for Vercel serverless deployments |

### 2. Build and Run with Docker Compose

```bash
docker compose up --build -d
```

Open `http://localhost:3000`. Persistent SQLite databases (`sunio.db`, `sunio_intent_knowledge_v2.db`) and uploaded files are stored in the `sunio_data` Docker volume mounted at `/app/data`.

### 3. Verify Health

```bash
curl http://localhost:3000/api/health
```
