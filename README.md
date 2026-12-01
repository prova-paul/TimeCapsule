# TimeCapsule

A private web app for sealing messages and photos into Capsules that open on a chosen future date.

- `frontend/`: Flutter web app ([frontend/CLAUDE.md](frontend/CLAUDE.md))
- `backend/`: NestJS API on PostgreSQL ([backend/CLAUDE.md](backend/CLAUDE.md))
- `docs/`: Requirement PRD, Technical PRD, implementation spec, ADRs
- `GLOSSARY.md`: the domain vocabulary

## Run it locally

The MVP runs on localhost only (ADR-0013): nothing is deployed to the cloud. Needs Node 24, Flutter 3.47.7, PostgreSQL and Mailpit.

1. **Database.** With Postgres.app: `createdb timecapsule && createdb timecapsule_test`. Or, with Docker: `cd backend && docker compose up -d` (Postgres and Mailpit together).
2. **Email.** Without Docker: `brew install mailpit && mailpit`. Read every email the app sends at <http://localhost:8025>.
3. **API** (port 3000):
   ```bash
   cd backend
   npm ci
   cp .env.example .env    # with Postgres.app set DATABASE_URL=postgres://localhost/timecapsule
   npm run db:migrate
   npm run dev
   ```
   Files are saved under `backend/.local-files/`. With no `OPENAI_API_KEY`, the AI assistant returns a marked sample text.
4. **Web app** (port 8788, use Chrome):
   ```bash
   cd frontend
   flutter run -d chrome --web-port 8788 --dart-define=API_BASE_URL=http://localhost:3000
   ```
5. Sign up at <http://localhost:8788>, open the verification email in Mailpit, then log in.

`/health` answers 503 "stale" on a fresh database until each job has run once; the orphan-file cleanup runs daily at 03:00.

Tests: `cd backend && DATABASE_URL=postgres://localhost/timecapsule_test npm test`, and `cd frontend && flutter test`. The Playwright suite and the production-like build are in `frontend/CLAUDE.md`.
