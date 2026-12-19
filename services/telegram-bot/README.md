# OTKAT Telegram Bot (MVP)

A free-first Telegram catalogue bot for OTKAT. It reads the shared public product manifest and does not maintain a second product database.

## Included commands

- `/start` — welcome and Store link.
- `/help` — command list.
- `/apps` — app list with product-page links.
- `/search <query>` — find by product ID or name.
- `/product <id or name>` — product status, platforms, limitations and links.
- `/downloads <id or name>` — currently available release assets and dedicated download page.

The bot only exposes releases marked `available` in the shared manifest. Test builds remain labelled as beta/experimental. It does not collect user profiles or store chat history.

## Free deployment target

Cloudflare Workers free tier is the initial candidate. Free limits and terms can change; check them before deployment. No payment method or paid plan is required by this source code. If free quotas are insufficient, pause or use a local development mode rather than enabling billing.

## Local checks

Requires Node.js 20+.

```bash
npm test
npm run check
```

## Configure a Telegram bot

1. Open [@BotFather](https://t.me/BotFather) in Telegram.
2. Run `/newbot`, choose a display name and username.
3. Save the token privately. Never paste it into source code, GitHub issues, or this repository.
4. Deploy this Worker using Wrangler from this folder.
5. Add encrypted Worker secrets:
   - `BOT_TOKEN`
   - `WEBHOOK_SECRET` (a long random value; use only letters, digits, underscore and hyphen).
6. Set the webhook URL using Telegram's `setWebhook` method and the secret token header. Example (replace placeholders locally; do not commit the command with real values):

```bash
curl -X POST "https://api.telegram.org/bot<YOUR_BOT_TOKEN>/setWebhook" \
  -d "url=https://<YOUR_WORKER_HOST>/" \
  -d "secret_token=<YOUR_WEBHOOK_SECRET>"
```

Telegram then sends updates to the Worker. The Worker validates `X-Telegram-Bot-Api-Secret-Token` before processing messages.

## Deployment outline

Install Wrangler locally with npm, authenticate with Cloudflare, then from this directory:

```bash
npx wrangler secret put BOT_TOKEN
npx wrangler secret put WEBHOOK_SECRET
npx wrangler deploy
```

Wrangler may ask you to sign in. Do not send credentials to ChatGPT. The account owner performs authentication and secret entry on their own device.

## Configuration

- `MANIFEST_URL` is set in `wrangler.toml` to the OTKAT Pages JSON manifest.
- Change it only if the canonical catalogue URL changes.
- The manifest is public data; never add private product notes or credentials to it.

## Security and scope

- Webhook secret validation is mandatory.
- Bot token is an encrypted deployment secret, never a repository variable.
- User input is escaped before HTML formatting.
- No arbitrary file uploads, payments, user tracking, or admin commands in MVP.
- Bot cannot make private downloads public; it only displays URLs explicitly listed as available.
- Do not deploy until the shared catalogue manifest is publicly available and its release URLs have been verified.
