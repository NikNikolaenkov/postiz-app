# VPS Deployment

This branch contains a production-oriented Docker Compose setup for deploying this Postiz fork on a VPS. aaPanel should handle the public domain, SSL certificate, and reverse proxy.

## Files

- `Dockerfile` builds this fork into a Postiz container.
- `docker-compose.prod.yml` runs Postiz, PostgreSQL, Redis, and Temporal.
- `.env.production.example` is the template for VPS secrets and public URLs.
- `deploy/deploy.sh` updates the server from Git and restarts the compose stack.
- `SOCIAL_INTEGRATIONS.md` explains production OAuth setup for TikTok, Instagram,
  Facebook, and YouTube/Shorts.

## First Deploy On VPS

```bash
cd /www/wwwroot
git clone YOUR_REPO_URL postiz-app
cd postiz-app

cp .env.production.example .env.production
nano .env.production

chmod +x deploy/deploy.sh
DEPLOY_BRANCH=main ./deploy/deploy.sh
```

Replace `YOUR_DOMAIN`, passwords, and `JWT_SECRET` in `.env.production` before the first run.

## aaPanel Reverse Proxy

Create the site/domain in aaPanel and proxy it to:

```text
http://127.0.0.1:4007
```

The compose file binds Postiz to `127.0.0.1` by default, so PostgreSQL, Redis, and Temporal are not publicly exposed.

## Autodeploy

Configure aaPanel Git deployment or your Git webhook to run:

```bash
cd /www/wwwroot/postiz-app
DEPLOY_BRANCH=main ./deploy/deploy.sh
```

If your deployment branch has another name, change `DEPLOY_BRANCH`.

## Useful Commands

```bash
docker compose -f docker-compose.prod.yml --env-file .env.production ps
docker compose -f docker-compose.prod.yml --env-file .env.production logs -f postiz
docker compose -f docker-compose.prod.yml --env-file .env.production restart postiz
```

## Notes

- The container runs the existing Postiz startup script, which applies Prisma schema changes on startup.
- `deploy/deploy.sh` creates a PostgreSQL dump before updating an already running stack.
- Keep `.env.production` only on the VPS. Do not commit it.
- Configure social networks using [SOCIAL_INTEGRATIONS.md](SOCIAL_INTEGRATIONS.md).
