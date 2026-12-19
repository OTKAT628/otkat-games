# OTKAT Product and Release Data Contract

This document defines the first shared data contract for OTKAT Store, Bot, Mobile Hub, Updates, API, Launcher, QA Center, and Control Center.

## Product record

Each product record should include:
- `id`: stable lowercase identifier, e.g. `otkat-pro-camera`.
- `name`: public product name.
- `category`: `app`, `game`, or `service`.
- `summary`: short description.
- `description`: full product description.
- `status`: one of the project lifecycle statuses.
- `platforms`: supported or planned platforms, clearly distinguished.
- `product_url`: product detail page.
- `downloads_url`: dedicated product download page.
- `repository_url`: optional source repository.
- `language`: supported UI languages.
- `last_updated`: ISO-8601 date.

## Release record

Each release should include:
- `version`: semantic or clearly documented version.
- `channel`: `stable`, `beta`, `alpha`, `nightly`, or `experimental`.
- `platform`: Android, Windows, Web, etc.
- `status`: `available`, `withdrawn`, or `planned`.
- `published_at`: ISO-8601 date/time.
- `asset_name`: exact filename.
- `asset_url`: stable URL.
- `file_type`: APK, ZIP, EXE, MSI, web, etc.
- `sha256`: checksum where available.
- `minimum_requirements`: known requirements; omit unknown values rather than inventing them.
- `release_notes_url`: changelog.
- `known_issues`: user-visible limitations.
- `verification`: build, automated test, manual QA and device QA evidence.

## Rules

1. Never list a planned platform as downloadable.
2. Never mark a debug build as stable.
3. Never list an expired Actions artifact as a permanent release.
4. A download must be checked before being shown as available.
5. Use exact release assets and checksums; do not generate fake download URLs.
6. Distinguish web preview from installable app.
7. Show supported features and limitations honestly.
8. Site and bot must consume the same data source.
9. API clients must tolerate missing optional fields and unknown future fields.
10. Do not include private notes, tokens, personal data, or internal-only repository URLs in public records.

## Example (illustrative schema only)

```json
{
  "schema_version": 1,
  "products": [
    {
      "id": "otkat-example",
      "name": "OTKAT Example",
      "category": "app",
      "status": "prototype",
      "product_url": "/apps/otkat-example/",
      "downloads_url": "/downloads/otkat-example/",
      "platforms": [
        {"name": "Android", "status": "experimental"}
      ]
    }
  ]
}
```

This example is a schema illustration, not a claim that OTKAT Example is a real release.
