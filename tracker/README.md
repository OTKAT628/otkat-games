# OTKAT Games Tracker

Steam + Epic Games discovery, deals and game intelligence. This project lives in its own `tracker/` workspace on the `feature/otkat-games-tracker` branch; it is not deployed and has not been merged into `main`.

## Current foundation

- Responsive React + TypeScript web client (also the planned Capacitor Android client).
- FastAPI backend with Steam Store / Steam Web API adapters and Epic free-promotions discovery.
- SQLite price snapshots as a zero-cost development default; PostgreSQL/Supabase can replace it for hosted use.
- Regional price lookups for RU, KZ, US and EU.
- Steam current-player count when the official endpoint provides it.
- Clear separation between public game data and user account authorization.

## Important platform limitations

- Steam and Epic do not provide a general public API that lets an unrelated third-party app silently add arbitrary paid/free games to a user's library. The app must send users to the official store/account flow to claim or purchase. No passwords, session cookies, Steam Guard codes, or Epic credentials are collected.
- Steam account linking / Epic account linking require supported OAuth or partner/developer credentials and a reviewed flow. Until credentials and scopes are configured, account buttons are explicitly marked as not connected rather than faking a connection.
- Epic free promotions are discovered from the publicly accessible store promotions feed; availability, country and time window must be rechecked at the store before claiming.
- Price history begins when OTKAT first records a price. It must not be presented as complete historical SteamDB data.
- Player counts and other analytics are shown only when supported by a trustworthy source; estimates are labeled as estimates or omitted.

## Run locally

Backend:
```bash
cd tracker/backend
python -m venv .venv
# Windows: .venv\\Scripts\\activate
# macOS/Linux: source .venv/bin/activate
pip install -r requirements.txt
uvicorn app.main:app --reload
```

Frontend:
```bash
cd tracker/frontend
npm install
npm run dev
```

Set `VITE_API_BASE_URL=http://127.0.0.1:8000` in `frontend/.env.local` if needed.

## Status

This is the initial implementation foundation, not a finished SteamDB/EpicDB replacement. Production hosting, account OAuth credentials, background price polling, notification delivery, full catalog indexing, legal/source review, Android packaging, and end-to-end testing remain future work.
