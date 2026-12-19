# OTKAT Telegram Bot

Free-first Telegram companion for the public OTKAT Store catalogue.

## Commands

- `/start`, `/menu` — welcome screen and interactive main menu.
- `/apps` — applications from the shared product manifest.
- `/games` — games from the same manifest when entries with category `game` are published.
- `/search <query>` — search by product ID or name.
- `/product <id or name>` — status, description, platforms, limitations and product/download links.
- `/downloads <id or name>` — only release assets explicitly marked `available`.
- `/about` — information about OTKAT.
- `/feedback <text>` — currently returns the feedback-channel status; it does not yet forward or store messages.
- `/help` — command list.

The bot uses inline Telegram buttons and reads the canonical public manifest; it does not maintain a second product database or store chat history.

## Current limitations

- The games section is ready to read `category: "game"` entries, but the public manifest currently contains app/service entries only. It will show a clear not-yet-connected message until game entries are published.
- Feedback is not yet delivered to an administrator.
- News broadcasts, subscriptions, admin controls, and user preferences are not implemented in this iteration.
- This repository code and passing CI do not mean the Worker is deployed or the Telegram webhook is connected.

## Free deployment

Cloudflare Workers is the intended first host. Confirm that the account's free plan is sufficient before deploying. Do not enable billing or a paid plan. If the free plan is insufficient, stop and choose another genuinely free option.

Requires Node.js 20+ for local checks:

```bash
npm test
npm run check
```

## Configure and deploy

1. Create the Telegram bot with [@BotFather](https://t.me/BotFather).
2. Keep the bot token private. If it has ever been pasted into a chat, revoke it with BotFather and use the replacement token.
3. Deploy this Worker from this directory using Wrangler.
4. Add encrypted Worker secrets named `BOT_TOKEN` and `WEBHOOK_SECRET`. The latter must be a long random value containing only letters, digits, underscore or hyphen.
5. Set the Telegram webhook URL to the deployed Worker URL and set Telegram's `secret_token` to the same `WEBHOOK_SECRET`.
6. Test `/start`, `/menu`, `/apps`, `/games`, `/search`, `/product`, and `/downloads` in Telegram.

Example webhook request (replace placeholders locally; never commit or send real secrets):

```bash
curl -X POST "https://api.telegram.org/bot<YOUR_BOT_TOKEN>/setWebhook" \
  -d "url=https://<YOUR_WORKER_HOST>/" \
  -d "secret_token=<YOUR_WEBHOOK_SECRET>"
```

Wrangler commands:

```bash
npx wrangler secret put BOT_TOKEN
npx wrangler secret put WEBHOOK_SECRET
npx wrangler deploy
```

Do not put secret values in source files, GitHub, screenshots, or chat messages.
