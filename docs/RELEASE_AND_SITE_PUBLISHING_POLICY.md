# OTKAT Release and Website Publishing Policy

## User-approved rule
Every OTKAT application and game that reaches a genuinely usable, installable, or launchable release must be represented on the OTKAT Games website.

## Release gates
A product must not be presented as a ready release merely because a folder, mockup, prototype, source code, or successful syntax check exists.

Before listing a version as ready:
1. The release artifact or hosted application must actually exist.
2. The relevant build must complete successfully.
3. The app must pass its product-specific functional checks.
4. The supported platform, version, requirements, and known limitations must be documented.
5. The download or launch link must be verified.
6. For installable packages, the package must be checked for integrity and basic launch/install behavior on a supported target where feasible.

## Website presentation
- Ready products: publish a product page with a verified download or launch link, version, platform, short feature summary, and requirements.
- In-development products: do not label them as downloadable releases. They may be shown in a development section only if explicitly useful and clearly marked as in development.
- Prototypes and internal experiments: keep in GitHub development branches unless deliberately approved for public preview.
- Updates: update the website release information only after the new version has passed the applicable checks.

## Project independence
Each application and game keeps its own folder, source, history, ideas, implementation records, architecture, tests, and release notes. Separate products must not be merged into a single application just to simplify the website catalogue.

## Safety of production changes
The user has authorized adding ready releases to the OTKAT Games website. This does not authorize unrelated redesigns, removal of existing site content, changing the main branch outside the release changes, or publishing unverified builds. Preserve the existing website and its content.

## Evidence and honesty
Reports must distinguish source code, successful CI, built artifact, manual QA, installable release, and website publication. Never claim a stage that has not been verified.
