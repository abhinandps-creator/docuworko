#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

command -v unzip >/dev/null 2>&1 || {
  echo "ERROR: unzip is required to publish the packaged DocuWorko pages."
  exit 1
}

# Use an explicit Workers Static Assets configuration, not dashboard autodetection.
if [[ ! -s "wrangler.toml" ]] || ! grep -Eq '^directory = "\."$' wrangler.toml; then
  echo 'ERROR: wrangler.toml must configure [assets] directory = ".".'
  exit 1
fi

if [[ -e "_redirects" ]]; then
  echo "ERROR: Remove _redirects; configure cross-domain redirects in Cloudflare Redirect Rules."
  exit 1
fi

shopt -s nullglob
archives=( *.zip )
if (( ${#archives[@]} == 0 )); then
  echo "ERROR: No release ZIP packages were found."
  exit 1
fi

required_archives=(
  about.zip contact.zip privacy.zip terms.zip guides.zip assets.zip
  edit-pdf-online.zip redact-pdf.zip sign-pdf.zip fill-pdf-form.zip merge-pdf.zip
  split-pdf.zip delete-pdf-pages.zip compress-pdf.zip pdf-to-jpg.zip jpg-to-pdf.zip
  protect-pdf.zip unlock-pdf.zip ocr-pdf.zip pdf-organizer.zip word-to-pdf.zip
  pdf-to-word.zip pdf-to-excel.zip pdf-to-powerpoint.zip compare-pdfs.zip pdf-chat.zip
)

for archive in "${required_archives[@]}"; do
  if [[ ! -s "$archive" ]]; then
    echo "ERROR: Missing required release archive: $archive"
    exit 1
  fi
  echo "Checking $archive ..."
  unzip -tq "$archive"
done

# Extract each release archive to the matching public URL directory.
for archive in "${archives[@]}"; do
  case "$archive" in
    guides.zip) destination="guides" ;;
    assets.zip) destination="assets" ;;
    *) destination="${archive%.zip}" ;;
  esac

  echo "Extracting $archive -> $destination/"
  # assets/ also contains the hand-maintained shared design stylesheet.
  # Merge the release bundle so it cannot delete that required file.
  if [[ "$archive" == "assets.zip" ]]; then
    mkdir -p "$destination"
  else
    rm -rf "$destination"
    mkdir -p "$destination"
  fi
  unzip -oq "$archive" -d "$destination"
done

# Restore hand-maintained guides after the legacy ZIP package is extracted.
# Their canonical URLs are also recorded in site-pages.txt and sitemap.xml.
# Keep source files under scripts/ (excluded from the deployed static asset tree).
if [[ -d "scripts/source-guides" ]]; then
  mkdir -p guides
  cp -R scripts/source-guides/. guides/
fi

# Publish tool routes as direct entries to their working in-browser panels.
cp "edit-pdf-online-redirect.html" "edit-pdf-online/index.html"

# These SEO landing pages are extracted from ZIPs; keep their primary action
# pointed at the exact workspace panel after every extraction/build.
sed -i 's|href="/">Open DocuWorko</a>|href="/?tool=redact#redact">Open DocuWorko</a>|g' redact-pdf/index.html
sed -i 's|href="/">Open DocuWorko</a>|href="/?tool=edit#fill">Open DocuWorko</a>|g' sign-pdf/index.html fill-pdf-form/index.html
sed -i 's|href="/">Open DocuWorko</a>|href="/?tool=merge#merge">Open DocuWorko</a>|g' merge-pdf/index.html
sed -i 's|href="/?tool=more#more">Open this tool</a>|href="/?tool=more#split">Open this tool</a>|g' split-pdf/index.html
sed -i 's|href="/?tool=more#more">Open this tool</a>|href="/?tool=more#delete">Open this tool</a>|g' delete-pdf-pages/index.html
sed -i 's|href="/?tool=more#more">Open this tool</a>|href="/?tool=more#compress">Open this tool</a>|g' compress-pdf/index.html
sed -i 's|href="/?tool=more#more">Open this tool</a>|href="/?tool=more#pdf-to-jpg">Open this tool</a>|g' pdf-to-jpg/index.html
sed -i 's|href="/?tool=more#more">Open this tool</a>|href="/?tool=more#jpg-to-pdf">Open this tool</a>|g' jpg-to-pdf/index.html
sed -i 's|href="/?tool=more#more">Open this tool</a>|href="/?tool=more#secure">Open this tool</a>|g' protect-pdf/index.html
sed -i 's|href="/?tool=more#more">Open this tool</a>|href="/?tool=more\&mode=unlock#secure">Open this tool</a>|g' unlock-pdf/index.html
sed -i 's|href="/?tool=more#more">Open this tool</a>|href="/?tool=more#ocr">Open this tool</a>|g' ocr-pdf/index.html

# Install the standard Google Tag Manager container snippet on every published HTML page.
# Page ZIPs are extracted above, so this runs after extraction on every build.
node <<'NODE'
const fs = require('fs');
const path = require('path');
const skip = new Set(['.git', 'node_modules', 'zeroupload']);
const id = 'GTM-TJKZM8RZ';
const script = `<!-- Google Tag Manager -->
<script>(function(w,d,s,l,i){w[l]=w[l]||[];w[l].push({'gtm.start':
new Date().getTime(),event:'gtm.js'});var f=d.getElementsByTagName(s)[0],
j=d.createElement(s),dl=l!='dataLayer'?'&l='+l:'';j.async=true;j.src=
'https://www.googletagmanager.com/gtm.js?id='+i+dl;f.parentNode.insertBefore(j,f);
})(window,document,'script','dataLayer','${id}');</script>
<!-- End Google Tag Manager -->`;
const noScript = `<!-- Google Tag Manager (noscript) -->
<noscript><iframe src="https://www.googletagmanager.com/ns.html?id=${id}"
height="0" width="0" style="display:none;visibility:hidden"></iframe></noscript>
<!-- End Google Tag Manager (noscript) -->`;
function removeMarkedBlock(html, begin, finish) {
  const a = html.indexOf(begin);
  if (a < 0) return html;
  const b = html.indexOf(finish, a);
  return b < 0 ? html : html.slice(0, a) + html.slice(b + finish.length);
}
let updated = 0;
function walk(dir) {
  for (const entry of fs.readdirSync(dir, { withFileTypes: true })) {
    if (skip.has(entry.name)) continue;
    const file = path.join(dir, entry.name);
    if (entry.isDirectory()) walk(file);
    else if (entry.isFile() && file.endsWith('.html')) {
      let html = fs.readFileSync(file, 'utf8');
      html = removeMarkedBlock(html, '<!-- Google Tag Manager -->', '<!-- End Google Tag Manager -->');
      html = removeMarkedBlock(html, '<!-- Google Tag Manager (noscript) -->', '<!-- End Google Tag Manager (noscript) -->');
      const head = html.match(/<head\b[^>]*>/i);
      if (!head) throw new Error('Cannot install GTM: missing <head> in ' + file);
      const headAt = html.indexOf(head[0]) + head[0].length;
      html = html.slice(0, headAt) + String.fromCharCode(10) + script + html.slice(headAt);
      const body = html.match(/<body\b[^>]*>/i);
      if (body) {
        const bodyAt = html.indexOf(body[0]) + body[0].length;
        html = html.slice(0, bodyAt) + String.fromCharCode(10) + noScript + html.slice(bodyAt);
      }
      fs.writeFileSync(file, html);
      updated++;
    }
  }
}
walk('.');
console.log('Installed standard Google Tag Manager ' + id + ' on ' + updated + ' HTML pages.');
NODE

# Remove literal backslash-n text accidentally emitted by earlier builds inside document heads.
# These are text nodes (not line breaks) and browsers display them above the site header.
node <<'NODE'
const fs = require('fs');
const path = require('path');
const skip = new Set(['.git', 'node_modules', 'zeroupload']);
let cleaned = 0;
function walk(dir) {
  for (const entry of fs.readdirSync(dir, { withFileTypes: true })) {
    if (skip.has(entry.name)) continue;
    const file = path.join(dir, entry.name);
    if (entry.isDirectory()) walk(file);
    else if (entry.isFile() && file.endsWith('.html')) {
      let html = fs.readFileSync(file, 'utf8');
      html = html.replace(/(<head\b[^>]*>)([\s\S]*?)(<\/head>)/i, (all, open, head, close) =>
        open + head.replace(/\\n/g, '') + close
      );
      fs.writeFileSync(file, html);
      cleaned++;
    }
  }
}
walk('.');
console.log('Removed legacy escaped-newline text from ' + cleaned + ' HTML heads.');
NODE

# Apply server-rendered metadata, direct answers, comparison content and reserved ad zones after ZIP extraction.
node scripts/seo-metadata.mjs redact-pdf/index.html templates/redact-pdf-seo.json
node scripts/enhance-redact-page.mjs

# AdSense verification is normalized site-wide after all source archives are extracted.



# Hard-remove legacy Adsterra injections from every published HTML page after
# archive extraction, so stale ZIP packages cannot reintroduce ad scripts.
node <<'NODE'
const fs = require('fs');
const path = require('path');
const skip = new Set(['.git', 'node_modules', 'zeroupload']);
function walk(dir) {
  for (const entry of fs.readdirSync(dir, { withFileTypes: true })) {
    if (skip.has(entry.name)) continue;
    const file = path.join(dir, entry.name);
    if (entry.isDirectory()) walk(file);
    else if (entry.isFile() && file.endsWith('.html')) {
      let html = fs.readFileSync(file, 'utf8');
      html = html
        .replace(/<script\b(?=[^>]*(?:bauval\.org|adsterra|1782a0478c8ece5943aea34e60b96092|410541886c8bec23ba5195c8d1d5c99c|84cc6ab4e5a44ddd105fad0e05bba8ff))[^>]*>[\s\S]*?<\/script>/gi, '')
        .replace(/<!--\s*Adsterra Social Bar\s*-->/gi, '')
        .replace(/<div\b[^>]*id=["']container-84cc6ab4e5a44ddd105fad0e05bba8ff["'][^>]*>[\s\S]*?<\/div>/gi, '');
      // Enable AdSense Auto ads on content pages only. Keep legal, contact,
      // error and redirect-only pages free of ad code.
      const relative = path.relative('.', file).split(path.sep).join('/');
      // Exclude only non-indexable error and redirect-only endpoints.
      const noAds = new Set(['404.html', 'edit-pdf-online-redirect.html']);
      const adsMeta = '<meta name="google-adsense-account" content="ca-pub-0162609664782344">';
      const adsTag = '<script async src="https://pagead2.googlesyndication.com/pagead/js/adsbygoogle.js?client=ca-pub-0162609664782344" crossorigin="anonymous"></script>';
      // Normalize rather than append: one current publisher meta tag and one
      // async AdSense loader in the head of each public page, never duplicates.
      html = html.replace(/<script\b(?=[^>]*adsbygoogle[.]js)[^>]*>[\s\S]*?<\/script>/gi, '');
      html = html.replace(/<meta\b(?=[^>]*name=["']google-adsense-account["'])[^>]*>/gi, '');
      if (!noAds.has(relative)) {
        const headClose = html.toLowerCase().lastIndexOf('</head>');
        if (headClose < 0) throw new Error('Cannot add AdSense code; missing head close in ' + relative);
        html = html.slice(0, headClose) + adsMeta + String.fromCharCode(10) + adsTag + String.fromCharCode(10) + html.slice(headClose);
      }
      fs.writeFileSync(file, html);
    }
  }
}
walk('.');

// The privacy ZIP is the source of truth during extraction. Add the Google
// advertising disclosure after extraction so the published page cannot drift.
const privacyPath = path.join('privacy', 'index.html');
if (fs.existsSync(privacyPath)) {
  let privacy = fs.readFileSync(privacyPath, 'utf8');
  const marker = 'id="google-advertising-disclosure"';
  if (!privacy.includes(marker)) {
    const disclosure = '<p><strong>Google Tag Manager:</strong> DocuWorko loads a Google Tag Manager container across its public pages. Tag Manager can load measurement, analytics or advertising tags configured in the publisher-controlled container. The repository shows the container loader but cannot establish which tags are currently published in the live Tag Manager account or which cookies they set. The site owner must audit that live container, keep this disclosure accurate, and configure consent controls before any non-essential tags run where consent is required. Do not assume that this privacy policy or the Tag Manager loader itself collects consent.</p><h2 id="google-advertising-disclosure">7. Advertising, cookies and Google services</h2><p>DocuWorko includes Google AdSense code for publisher site verification and may display advertisements if the site is approved and advertising is enabled. When Google ads are served, Google and its advertising partners may use cookies, web beacons, IP addresses and other identifiers to collect or receive information from this website and other websites or apps. They may use this information to provide, measure and personalize advertising, subject to your choices and applicable law. Third parties, including Google, may place and read cookies in your browser or use web beacons and IP addresses as a result of ad serving.</p><p>Learn <a href="https://policies.google.com/technologies/partner-sites" rel="noopener noreferrer">how Google uses data when you use partner sites or apps</a>. You can review or change Google ad personalization settings at <a href="https://adssettings.google.com/" rel="noopener noreferrer">Google Ads Settings</a>. Your browser also provides controls to block or delete cookies; blocking cookies may affect some website features and advertising.</p><p>Where required, advertising consent choices for visitors in the European Economic Area, the United Kingdom and Switzerland must be collected through a Google-certified consent management platform before relevant ads are served. The advertising providers may process information under their own privacy policies.</p>';
    if (!privacy.includes('</section></main>')) {
      throw new Error('Could not locate the privacy policy insertion point.');
    }
    privacy = privacy.replace('</section></main>', disclosure + '</section></main>');
    fs.writeFileSync(privacyPath, privacy);
  }
}
NODE

if ! grep -q 'read()?.marketing' cookie-consent.js; then echo 'ERROR: Adsterra loader must be gated by marketing consent.'; exit 1; fi
if grep -R -n -E 'bauval[.]org|adsterra|1782a0478c8ece5943aea34e60b96092|410541886c8bec23ba5195c8d1d5c99c|84cc6ab4e5a44ddd105fad0e05bba8ff' --include='*.html' --include='*.js' --include='*.css' --exclude='cookie-consent.js' .; then
  echo "ERROR: A direct Adsterra script or identifier remains outside the consent manager."
  exit 1
fi

# Keep page-level canonical and Open Graph URLs aligned with production.
find . -type f -name '*.html' -not -path './.git/*' -exec sed -i \
  -e 's#https://docuworko[.]com#https://docuworko.online#g' \
  -e 's#http://docuworko[.]com#https://docuworko.online#g' {} +

# Apply validated, build-time metadata after extracting the source page archives.
node scripts/seo-metadata.mjs redact-pdf/index.html templates/redact-pdf-seo.json
node scripts/enhance-redact-page.mjs

# Keep the legacy privacy URL as a duplicate of the preferred privacy-policy URL.
sed -i 's#https://docuworko[.]online/privacy/#https://docuworko.online/privacy-policy/#g' privacy/index.html

# Publish the requested privacy-policy URL while retaining the legacy /privacy/ route.
mkdir -p privacy-policy
cp privacy/index.html privacy-policy/index.html
sed -i 's#https://docuworko[.]online/privacy/#https://docuworko.online/privacy-policy/#g; s#href="/privacy/"#href="/privacy-policy/"#g' privacy-policy/index.html
find . -type f -name '*.html' -not -path './.git/*' -exec sed -i 's#href="/privacy/"#href="/privacy-policy/"#g' {} +

required_pages=(
  about contact privacy privacy-policy terms guides
  edit-pdf-online redact-pdf sign-pdf fill-pdf-form merge-pdf
  split-pdf delete-pdf-pages compress-pdf pdf-to-jpg jpg-to-pdf
  protect-pdf unlock-pdf ocr-pdf pdf-organizer word-to-pdf
  pdf-to-word pdf-to-excel pdf-to-powerpoint compare-pdfs pdf-chat
)

for page in "${required_pages[@]}"; do
  if [[ ! -s "$page/index.html" ]]; then
    echo "ERROR: Missing or empty page entry point: $page/index.html"
    exit 1
  fi
done

if [[ ! -s "assets/docuworko-tools.js" || ! -s "assets/docuworko-tools.css" || ! -s "assets/docuworko-design.css" ]]; then
  echo "ERROR: Required shared tool assets were not extracted."
  exit 1
fi

required_root_files=(edit-pdf-online-redirect.html index.html 404.html favicon.svg og-image.png robots.txt sitemap.xml llms.txt site.webmanifest sw.js _headers .assetsignore ads.txt d4b8e2f7a91c4d6e8f3b5a0c7d2e9f61.txt)
for file in "${required_root_files[@]}"; do
  if [[ ! -s "$file" ]]; then
    echo "ERROR: Missing required root website file: $file"
    exit 1
  fi
done

if ! grep -qx 'google.com, pub-0162609664782344, DIRECT, f08c47fec0942fa0' ads.txt; then
  echo "ERROR: ads.txt is missing the verified Google AdSense publisher declaration."
  exit 1
fi

# Every indexable public page must carry exactly one AdSense meta tag and loader in <head>.
node <<'NODE'
const fs = require('fs');
const path = require('path');
const skip = new Set(['.git', 'node_modules', 'zeroupload']);
const excluded = new Set(['404.html', 'edit-pdf-online-redirect.html']);
const errors = [];
function walk(dir) {
  for (const entry of fs.readdirSync(dir, { withFileTypes: true })) {
    if (skip.has(entry.name)) continue;
    const file = path.join(dir, entry.name);
    if (entry.isDirectory()) walk(file);
    else if (entry.isFile() && file.endsWith('.html')) {
      const relative = path.relative('.', file).split(path.sep).join('/');
      const html = fs.readFileSync(file, 'utf8');
      const head = html.match(/<head\b[^>]*>([\s\S]*?)<\/head>/i)?.[1] || '';
      const scripts = (html.match(/<script\b(?=[^>]*adsbygoogle[.]js)[^>]*>[\s\S]*?<\/script>/gi) || []).length;
      const metas = (html.match(/<meta\b(?=[^>]*name=["']google-adsense-account["'])[^>]*>/gi) || []).length;
      if (excluded.has(relative)) {
        if (scripts || metas) errors.push(relative + ': verification tag must be absent on this non-content route');
      } else if (scripts !== 1 || metas !== 1 || !head.includes('adsbygoogle.js') || !head.includes('google-adsense-account')) {
        errors.push(relative + ': expected exactly one AdSense loader and publisher meta tag inside <head>');
      }
    }
  }
}
walk('.');
if (errors.length) {
  console.error('AdSense head verification check failed:');
  for (const error of errors) console.error(' - ' + error);
  process.exit(1);
}
console.log('AdSense verification check passed: one loader and one publisher meta tag in every indexable public page head.');
NODE

if ! grep -q 'pagead2.googlesyndication.com/pagead/js/adsbygoogle.js' guides/index.html; then
  echo "ERROR: AdSense verification code is missing from the substantive guides page."
  exit 1
fi

if ! grep -q 'id="google-advertising-disclosure"' privacy-policy/index.html; then
  echo "ERROR: Privacy policy is missing the Google advertising disclosure."
  exit 1
fi

node --check assets/docuworko-tools.js
node --check scripts/ping-indexnow.mjs
node scripts/check-inline-js.cjs
if grep -Fq '<head>\\n' index.html; then
  echo 'ERROR: index.html contains a literal escaped newline immediately after <head>.'
  exit 1
fi
node scripts/check-links.cjs
node scripts/validate-seo.cjs
if grep -R -n -E 'https?://docuworko[.]com' --include='*.html' --exclude-dir=.git .; then
  echo "ERROR: A page still contains the retired .com canonical/social domain."
  exit 1
fi

echo "DocuWorko build check passed: all archives, page entry points, shared assets and Wrangler configuration are valid."

# Final site-wide cleanup: remove visible escaped newline tokens from HTML text nodes.
# Keep script/style/code contents and all markup/attributes unchanged.
node <<'NODE'
const fs = require('fs');
const path = require('path');
const skip = new Set(['.git', 'node_modules', 'zeroupload']);
let cleanedFiles = 0;
let removedTokens = 0;
function cleanTextNodes(html) {
  return html.replace(/(<script\b[\s\S]*?<\/script\s*>|<style\b[\s\S]*?<\/style\s*>|<pre\b[\s\S]*?<\/pre\s*>|<code\b[\s\S]*?<\/code\s*>|<!--[\s\S]*?-->|<[^>]*>|[^<]+)/gi, token => {
    if (token.startsWith('<')) return token;
    const next = token.replace(/\\n/g, '');
    if (next !== token) removedTokens += (token.match(/\\n/g) || []).length;
    return next;
  });
}
function walk(dir) {
  for (const entry of fs.readdirSync(dir, {withFileTypes:true})) {
    if (skip.has(entry.name)) continue;
    const file = path.join(dir, entry.name);
    if (entry.isDirectory()) walk(file);
    else if (entry.isFile() && file.endsWith('.html')) {
      const oldHtml = fs.readFileSync(file, 'utf8');
      const withConsent = /cookie-consent\\.js/i.test(oldHtml)
        ? oldHtml
        : oldHtml.replace(/<\\/body\\s*>/i, '<script src="/cookie-consent.js" defer></script>\\n</body>');
      const newHtml = cleanTextNodes(withConsent);
      if (newHtml !== oldHtml) {
        fs.writeFileSync(file, newHtml);
        cleanedFiles++;
      }
    }
  }
}
walk('.');
console.log('Site-wide HTML text cleanup: ' + removedTokens + ' escaped newline token(s) removed from ' + cleanedFiles + ' file(s).');
NODE
