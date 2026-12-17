# DocuWorko — static PDF toolkit

DocuWorko is a static browser-based PDF toolkit prepared for Cloudflare Workers Static Assets. PDF operations run in the visitor's browser; the site does not require a PDF-processing backend, API token, database, or build dependencies.

## Deploy to Cloudflare Workers from GitHub

This repository is a plain static HTML site. In Cloudflare Workers Builds, connect the GitHub repository and use:

| Setting | Value |
|---|---|
| Project name | `docuworko` |
| Production branch | `main` |
| Framework preset | `None` |
| Build command | `bash scripts/build.sh` |
| Build output directory | `.` |
| Deploy command | `npx wrangler deploy` |
| Root directory | `/` (repository root) |

The build command must run before the deploy command so the page ZIP packages are extracted. `_redirects` is intentionally limited to relative redirects because Workers Static Assets rejects absolute redirect targets. Configure any cross-domain redirect (such as the legacy domain) with a Cloudflare Redirect Rule in the dashboard. See [CLOUDFLARE-DEPLOY.txt](CLOUDFLARE-DEPLOY.txt) for details.

## Push this project to a new GitHub repository

Extract the release ZIP, open a terminal in the extracted folder, and run:

```bash
git init
git branch -M main
git add .
git commit -m "Initial DocuWorko release"
git remote add origin https://github.com/YOUR_GITHUB_USERNAME/docuworko.git
git push -u origin main
```

Create the GitHub repository first and leave it empty (do not initialize it with a README or license).

## Included pages and features

The package includes the PDF workspace, split/merge/delete/compress, image conversion, redaction, fill & sign, password protection/unlock, OCR, PDF organizer, Word/Excel/PowerPoint conversion, visual PDF comparison, local keyword passage retrieval, guide pages, About, Contact, Privacy and Terms pages.

Some conversion features are approximate. PDF-to-Word extracts selectable text and may not retain layout; PDF-to-Excel infers rows and columns and needs review; PDF-to-PowerPoint uses page images; local PDF chat finds relevant text passages and is not generative AI. Compression may rasterize pages; redaction output is rasterized. Inspect each generated document before relying on it.

## Before public launch

- Test all tools with real sample files on desktop and mobile browsers.
- Verify `docuworko.online` is connected and canonical before submitting its sitemap.
- Monitor the support/privacy address shown on the Contact and Privacy pages.
- Review the site's privacy and advertising disclosures for your actual use and location.
- No search position, traffic level, or AdSense approval is guaranteed.

## Privacy note

Selected documents are processed in the visitor's browser and are not sent to a DocuWorko document-processing server. Some libraries and OCR language data load from public CDNs, whose providers receive ordinary network metadata. Offline operation is not guaranteed.

## Submit sitemap URLs to IndexNow

After a successful production deployment, submit the canonical URLs in the live sitemap:

```bash
node scripts/ping-indexnow.mjs
```

The repository includes the public IndexNow verification file at `/d4b8e2f7a91c4d6e8f3b5a0c7d2e9f61.txt`. The script reads `https://docuworko.online/sitemap.xml` and submits only URLs on the configured site origin. Optional environment overrides are `SITE_ORIGIN`, `INDEXNOW_KEY`, and `INDEXNOW_KEY_LOCATION`. A successful HTTP response means the submission request was accepted; it does not guarantee crawling or indexing.
