# Content Studio: Developer Guide

This is your own deployment of [Postiz](https://github.com/gitroomhq/postiz-app) (AGPL-3.0): a tool that schedules and publishes posts to social channels. This guide covers what runs, how to run it, and how to manage it. Keys and redirect URLs for each social network are in [SOCIAL_PLATFORMS_SETUP.md](SOCIAL_PLATFORMS_SETUP.md).

## 1. What runs

| Piece | Where | Port | Job |
| --- | --- | --- | --- |
| Frontend (Next.js) | `apps/frontend` | 4200 | The web UI. Also serves uploaded files at `/uploads` |
| Backend (NestJS) | `apps/backend` | 3000 | API, login, OAuth, public API, MCP. API docs at `/docs` |
| Orchestrator (NestJS + Temporal worker) | `apps/orchestrator` | 3002 | **Publishes scheduled posts**, refreshes tokens, sends emails |
| PostgreSQL 17 | Docker `postiz-postgres` | 5432 | All application data |
| Redis 7 | Docker `postiz-redis` | 6379 | Cache, rate limits, OAuth state |
| Temporal + its Postgres + Elasticsearch | Docker `temporal*` | 7233 | Durable job scheduler |
| Temporal UI | Docker `temporal-ui` | 8080 | Inspect scheduled and failed jobs |
| pgAdmin, RedisInsight (optional) | Docker | 8085, 5540 | Database and cache browsers |
| Cloudflare tunnel `postiz` | `%USERPROFILE%\.cloudflared\config.yml` | n/a | `postiz.mosen.dev` → 4200, `api-postiz.mosen.dev` → 3000 |

If the orchestrator or Temporal is down, the UI still works and posts can still be scheduled, but **nothing gets published**.

## 2. Daily operation

Start everything:

```bat
start-postiz.bat
```

After changing code or `.env`, rebuild as well:

```bat
start-postiz.bat build
```

The script starts Docker Desktop and the containers, waits for Temporal, builds anything missing, then runs the tunnel, backend, orchestrator and frontend in one window. Closing the window stops the apps (containers keep running).

- `restart-postiz.bat` (run as administrator) first resets Windows NAT. Use it for `EACCES` port errors.
- Keep the Windows service `postgresql-x64-18` **stopped**. It would compete with the Docker database for port 5432.
- The PC must be on and awake at the scheduled time. A recurring workflow picks up missed posts once the stack is running again (the script sets `RUN_CRON=true`), but only those due in the **last 2 days**, on channels that are still connected. Check older ones by hand.
- Memory is tight on 16 GB. Close heavy programs before building. pgAdmin and RedisInsight can stay stopped.

For development with hot reload, start the containers and then run `pnpm run dev`.

## 3. First-time install on another machine

1. Install Node 22.23.x (the version the project declares), pnpm 10.6.1 and Docker Desktop.
2. `pnpm install`
3. Copy `studio.env.example` to `.env` and set `JWT_SECRET` (section 4).
4. `docker compose -f docker-compose.dev.yaml up -d`
5. `pnpm run prisma-db-push` to create the tables.
6. For public access, install `cloudflared` and create a tunnel config in `%USERPROFILE%\.cloudflared\config.yml`. Without one the script runs locally only.
7. `start-postiz.bat build`
8. Open the app and register the first account.

## 4. Configuration (`.env` in the repo root)

Never commit `.env`. [studio.env.example](studio.env.example) holds all the settings below, ready to copy or merge. Without `DATABASE_URL` the backend and orchestrator will not start. Settings the studio needs:

| Variable | Value for this setup |
| --- | --- |
| `DATABASE_URL` | `postgresql://postiz-local:postiz-local-pwd@localhost:5432/postiz-db-local` (matches the compose file, not `.env.example`) |
| `REDIS_URL` | `redis://localhost:6379` |
| `JWT_SECRET` | Long random string. Changing it logs everyone out |
| `FRONTEND_URL` | `https://postiz.mosen.dev` (no trailing slash) |
| `NEXT_PUBLIC_BACKEND_URL` | `https://api-postiz.mosen.dev` |
| `BACKEND_INTERNAL_URL` | `http://localhost:3000` |
| `IS_GENERAL` | `true` |
| `STORAGE_PROVIDER` | `local` |
| `UPLOAD_DIRECTORY` | A folder outside the repo, e.g. `D:/postiz-uploads` |
| `NEXT_PUBLIC_UPLOAD_STATIC_DIRECTORY` | `/uploads` |
| `DISABLE_REGISTRATION` | `true` once your account exists. The site is public |

`MAIN_URL` is reported as missing by the startup check; set it to the same value as `FRONTEND_URL`.

To see which variables are set, without printing any values:

```bat
node -e "const e=require('dotenv').parse(require('fs').readFileSync('.env'));for(const[k,v]of Object.entries(e))console.log(v?'set  ':'EMPTY',k)"
```

### Optional features

| Feature | Variables |
| --- | --- |
| AI assistant, AI images, auto-post writing (currently skipped) | `OPENAI_API_KEY`; `FAL_KEY`, `ELEVENSLABS_API_KEY`, `TRANSLOADIT_AUTH`, `TRANSLOADIT_SECRET` for video extras; `TAVILY_API_KEY` for web research in the agent |
| Email (invites, activation, notifications) | `EMAIL_PROVIDER` = `resend`, `ses` or `nodemailer`, `EMAIL_FROM_ADDRESS`, `EMAIL_FROM_NAME`, plus that provider's keys. Unset means accounts activate immediately |
| Encrypt channel tokens in the database | `ENCRYPTION_PROVIDER=local`, `ENCRYPTION_KEY` (32 random bytes, base64). Losing the key means reconnecting every channel |
| Cloud media storage | `STORAGE_PROVIDER=cloudflare` and the `CLOUDFLARE_*` variables |
| Payments, short links, marketplace | Not needed for a private studio |

## 5. Connecting channels

1. Create a developer app on the network's portal. Use the redirect URL `https://postiz.mosen.dev/integrations/social/<platform>`.
2. Put the ID and secret in `.env` yourself.
3. Restart (`start-postiz.bat`).
4. In the app, choose **Add Channel** and authorise.

The add-channel screen lists every provider whether or not it has keys. `HIDDEN_PROVIDERS="tiktok,x"` hides the ones you don't use.

Each network has its own gate, and none of them can be bypassed from this code:

| Network | What to expect |
| --- | --- |
| LinkedIn | The provider requests organisation scopes even for a personal profile, so the app needs the Community Management API, which LinkedIn reviews |
| Facebook + Instagram | One Meta app. Instagram must be a Business or Creator account linked to a Page. In development mode only people with a role on the app can connect; others need App Review |
| YouTube | Google Cloud OAuth client with YouTube Data and Analytics APIs. Uploads from an unaudited API project are locked to private |
| TikTok | App review and verification of your media domain. Unaudited apps can only post privately |
| X | Developer account with OAuth 1.0a keys. API usage can be paid |
| Bluesky, Mastodon, Dev.to, Medium, Hashnode, WordPress, Lemmy, Telegram and others | Little or no review. Good ones to test with first |

## 6. How a post gets published

1. The UI calls `POST /posts` on the backend.
2. `PostsService` saves the post and starts the workflow `postWorkflowV112` in Temporal.
3. The workflow sleeps until the publish time.
4. The orchestrator runs the post activity, which calls the network's provider class.
5. The result is stored on the post. Failures show in the app and in Temporal UI (`http://localhost:8080`).

## 7. Managing the system

**Health checks**

```bat
docker ps
docker exec temporal-admin-tools temporal operator cluster health --address temporal:7233
docker logs temporal --tail 50
curl http://localhost:3002/health/status
```

**Backup.** Back up three things: the database, the upload folder and `.env`.

```bat
docker exec postiz-postgres pg_dump -U postiz-local -Fc -f /tmp/postiz.dump postiz-db-local
docker cp postiz-postgres:/tmp/postiz.dump .\postiz.dump
```

**Data safety.** Database, scheduler and search data live in Docker volumes. `docker compose down` keeps them; `docker compose down -v` deletes them. `pnpm run prisma-reset` wipes the database.

**Security.** The compose file is meant for development: its database passwords are public, and ports 5432, 6379, 7233 and 8080 listen on all network interfaces. Only 4200 and 3000 go through the tunnel. Do not forward the others on your router, and don't run this on an untrusted network.

**Updating from upstream Postiz**

1. Back up.
2. `git remote add upstream https://github.com/gitroomhq/postiz-app.git` (once), then `git fetch upstream` and merge.
3. `pnpm install`
4. `pnpm run prisma-db-push` and read any data-loss warning before accepting.
5. `start-postiz.bat build`

## 8. Changing the code

```
apps/backend          controllers (thin)
apps/orchestrator     Temporal workflows and activities
apps/frontend         UI (src/app routes, src/components)
apps/extension        browser extension for cookie-based networks
apps/sdk, commands    public SDK, CLI tasks
libraries/nestjs-libraries   most server logic: services, repositories, providers, Prisma schema
libraries/helpers, react-shared-libraries   shared code
```

Rules (full list in [CLAUDE.md](CLAUDE.md)):

- pnpm only.
- Backend layers: DTO → Controller → Service → Repository. Prisma only, no raw SQL.
- Frontend: SWR with `useFetch`, one hook per request, Tailwind 3, no UI packages from npm.
- Never edit a workflow that is already on `main`; add a new version.
- Network-specific logic goes in its provider class (`libraries/nestjs-libraries/src/integrations/social/`), never in generic code. To add a network, add a provider there and register it in `integration.manager.ts`.

Schema: `libraries/nestjs-libraries/src/database/prisma/schema.prisma`. Public API: `/public/v1` with the API key from Settings.

## 9. Troubleshooting

| Symptom | Cause and fix |
| --- | --- |
| `Module '"@prisma/client"' has no exported member ...` | Client not generated: `pnpm run prisma-generate` |
| `Cannot find module '...'` at startup | Incomplete install: `pnpm install` |
| Scheduled posts stay queued | Orchestrator or Temporal is down. Check the script window and `docker ps` |
| `temporal` container exits | It started before its database. It now restarts by itself; `docker logs temporal` if it loops |
| `EACCES` or port in use | Run `restart-postiz.bat` as administrator |
| OAuth "redirect URI mismatch" | The URL in the network's portal must match `https://postiz.mosen.dev/integrations/social/<platform>` exactly |
| Uploads return 404 | Check `STORAGE_PROVIDER`, `UPLOAD_DIRECTORY`, `NEXT_PUBLIC_UPLOAD_STATIC_DIRECTORY`, then rebuild |
| Out of memory while building | Close other programs and build again |
