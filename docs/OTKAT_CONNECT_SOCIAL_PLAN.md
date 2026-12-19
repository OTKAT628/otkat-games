# OTKAT Connect & OTKAT Social — project plan
Date: 2026-12-19
Status: ACCEPTED FOR PRODUCT PLANNING; implementation not yet started.

## Product split
Two independent products sharing OTKAT ID where practical. Do not merge them into one app.

### OTKAT Connect — messenger
A Telegram-like communication app: private and group chats, channels, public communities, message replies/reactions, media and file sharing, voice messages, calls as a later phase, search, moderation/reporting, blocking, privacy controls, multi-device sync and notifications. No anonymous-chat product: the user explicitly chose not to build an anonymous chat.

### OTKAT Social — public social network
A public-facing social platform combining feed concepts from Instagram, Facebook and VK: public posts, photos/videos, profiles, follows/friends, likes, comments, reposts, hashtags, discovery, stories and creator pages. Users can publish posts for general public viewing, with audience controls, reporting, moderation, privacy and account safety.

## Shared foundation
- OTKAT ID authentication and profiles, subject to end-to-end verification.
- Separate applications, modules, release tracks and product roadmaps.
- Shared media upload/storage service only after access control, abuse prevention and cost limits are designed.
- Backend/API, database migrations, moderation tools, rate limits, privacy/security review and data export/delete flows.
- Free-first development; do not assume paid hosting or paid APIs.

## Delivery stages
1. Requirements and architecture.
2. Functional local prototype.
3. Backend, authentication and persistent storage.
4. Messaging/feed and media workflows.
5. Moderation, reporting, privacy and security.
6. Web/mobile clients, CI and device QA.
7. Release only with explicit user approval.

## Constraints
- Do not implement anonymous random chat.
- Public posts must be viewable by the intended public audience; private profiles and audience restrictions must also be supported.
- Never expose API keys in client code or repository.
- Do not claim a working network service until backend, authentication, persistence and real-device/network tests pass.
- No deployment, publication, merge to main or production changes without explicit approval.
