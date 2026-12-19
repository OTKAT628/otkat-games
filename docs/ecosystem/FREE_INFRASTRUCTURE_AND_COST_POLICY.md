# OTKAT Free Infrastructure and Cost Policy

**Policy owner:** OTKAT project owner  
**Default budget:** 0 (zero)  
**Approval required:** any paid plan, paid API, domain purchase, VPS, cloud upgrade, paid asset, or usage that may incur charges.

## Rules

- Do not enter payment details or enable billing as a workaround for a free-tier limit.
- Do not assume a service remains free forever; verify current plan terms before adopting it.
- Set usage alerts/quotas where the provider offers them.
- Prefer static hosting, local-first operation, open-source dependencies, and generated release files.
- Keep a documented exit path so the project can move providers without rewriting all products.
- If a free tier becomes insufficient, reduce scope, cache, self-host locally, or pause the feature. Ask the owner before spending.

## Candidate free-first stack

| Need | Initial candidate | Guardrails / fallback |
|---|---|---|
| Git repository and issue tracking | GitHub Free | Public source only where intended; keep secrets out of repo |
| Static site | GitHub Pages | Static content only; no server-side runtime |
| CI builds | GitHub Actions Free allowance | Avoid unnecessary matrix builds; retain artifacts only as long as needed |
| Stable release files | GitHub Releases | Check repository limits and asset size; checksum files |
| Catalogue/API | Versioned JSON in repository / Pages | Static read-only API first; Worker only if static hosting is insufficient |
| Telegram bot | Telegram Bot API + free serverless tier | Webhook secret validation; never expose bot token |
| Database/auth | Existing OTKAT ID Supabase project | Free-tier pause/quotas; do not store sensitive data unnecessarily |
| Edge functions | Cloudflare Workers Free candidate | Confirm current quotas and terms before deployment |
| Documentation | Markdown in GitHub | Keep docs versioned with source |
| Community | Telegram channel/group | Moderation, anti-spam, clear rules |
| Asset handoff | Existing Dropbox free account | Respect the account's 2 GB quota; no assumption of public hosting |
| Local build tools | Open-source SDKs and local development | Document setup and reproducible commands |

## Important limitations

- Free plans can change, pause inactive projects, throttle usage, limit build minutes, impose storage caps, or restrict commercial use.
- GitHub Actions artifacts are temporary and expire; they are not the permanent release archive.
- GitHub Pages is static hosting; it cannot directly run a long-lived bot process or private API server.
- Telegram Bot API is free to use for bot messaging, but the code still needs an execution environment.
- Supabase is not a substitute for a backup plan; export critical data and document recovery.
- Cloud synchronization can create storage, bandwidth, and privacy costs. It is not a P0 requirement.

## Secret handling

Never commit:
- Telegram bot token.
- Supabase service-role key.
- API keys or OAuth client secrets.
- Android signing keystore or passwords.
- User credentials or private data.

Use GitHub Actions secrets only after the owner has configured them. Prefer limited-scope keys and rotate compromised credentials. Public web builds may contain only public/anon client keys designed for browser use, with server-side policies enforcing access.

## Decision record

If a required capability cannot be delivered on a free tier:
1. State what is blocked and why.
2. Offer a reduced free implementation.
3. Offer a self-host/local alternative if reasonable.
4. State the exact cost only if the owner asks for paid alternatives.
5. Wait for explicit approval before enabling any paid service.

## Free-first release approach

- Static catalogue and download metadata: GitHub Pages.
- Permanent release assets: GitHub Releases, after artifact review.
- Temporary QA artifacts: GitHub Actions artifacts, labelled as temporary.
- Bot: serverless webhook where free quotas are sufficient; polling/local mode for development.
- Community: Telegram group/channel.
- Mobile Hub: responsive website/PWA first; native app only when justified.
- Launcher: open-source Windows app, no auto-update until signature/checksum verification is implemented.
