# The MVP runs on localhost only

For now TimeCapsule is built and tested entirely on one machine. Hosting is out of the MVP scope: no Render, Cloudflare Pages, staging or production environment, and nothing is configured or deployed in the cloud. This defers the hosting parts of ADR-0006, ADR-0008 and ADR-0012, and the deploy steps of TPRD §11 and D-18/D-19. Product behaviour, business rules and the data model are unchanged.

| Piece | MVP (localhost) | Later, when hosting is back in scope |
|---|---|---|
| Web app | `flutter run -d chrome --web-port 8788` or the release build served by `wrangler pages dev` (a local emulator, nothing uploaded) | Cloudflare Pages with `web/_headers` |
| API | NestJS on `localhost:3000` | Render Docker service (`backend/Dockerfile` kept) |
| Database | Local PostgreSQL: Postgres.app or `backend/docker-compose.yml` | Supabase as managed PostgreSQL (ADR-0012), or any Postgres: only `DATABASE_URL` changes |
| Email | Mailpit (`localhost:1025`, inbox at `localhost:8025`) | Resend over SMTP |
| Files | `LocalFileStorage`: files on disk, read through HMAC-signed 1-hour URLs on `/local-files/:key`, chosen when `R2_BUCKET` is empty | Cloudflare R2 (ADR-0008), chosen when `R2_BUCKET` is set |
| AI assistant | Real OpenAI when `OPENAI_API_KEY` is set; otherwise a local sample text marked "not written by AI" | OpenAI, model per O-2 |
| Error reporting | Off unless `SENTRY_DSN` is set | Sentry |
| CI | GitHub Actions runs typecheck, tests, analyse, build and Playwright on a local emulator; no deploy jobs | Staging → Playwright → approved production (D-19) |

Rules that keep the later move cheap:

- No Supabase-specific dependency in the app or migrations. The Supabase lockdown migration (`0001`) does nothing where the `anon`, `authenticated` and `service_role` roles don't exist. CI still creates those roles once to prove the migration works if Supabase is chosen later.
- The `FileStorage` and `MessageGenerator` ports are unchanged; the local adapters are picked by env, so switching to R2 or OpenAI needs config only.
- The local file route serves only a key whose signature and expiry are valid, the same access check as an R2 pre-signed URL (ADR-0009).

We accept that NFR-03's cold-load budget is measured on the local emulator rather than a hosted CDN, that the D-14 real-inbox check waits for a real SMTP provider, and that the job-health endpoint is polled by nobody until an uptime monitor (O-3) exists.
