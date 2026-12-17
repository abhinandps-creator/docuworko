#!/usr/bin/env node
/**
 * Submit DocuWorko's canonical sitemap URLs to IndexNow.
 * Run manually after a successful production deployment:
 *   node scripts/ping-indexnow.mjs
 */
import { readFile } from "node:fs/promises";

const origin = (process.env.SITE_ORIGIN || "https://docuworko.online").replace(/\/$/, "");
const key = process.env.INDEXNOW_KEY || "d4b8e2f7a91c4d6e8f3b5a0c7d2e9f61";
const keyLocation = process.env.INDEXNOW_KEY_LOCATION || `${origin}/${key}.txt`;
const sitemapUrl = `${origin}/sitemap.xml`;

if (!/^[a-f0-9]{32,128}$/i.test(key)) {
  throw new Error("INDEXNOW_KEY must be a 32–128 character hexadecimal key.");
}

const sitemapResponse = await fetch(sitemapUrl);
if (!sitemapResponse.ok) {
  throw new Error(`Could not fetch sitemap (${sitemapResponse.status}): ${sitemapUrl}`);
}
const sitemap = await sitemapResponse.text();
const urls = [...sitemap.matchAll(/<loc>\s*(https?:\/\/[^<\s]+)\s*<\/loc>/gi)]
  .map(match => match[1])
  .filter(url => new URL(url).origin === origin);

if (!urls.length) throw new Error("No canonical URLs for SITE_ORIGIN were found in sitemap.xml.");

const response = await fetch("https://api.indexnow.org/indexnow", {
  method: "POST",
  headers: { "content-type": "application/json; charset=utf-8" },
  body: JSON.stringify({
    host: new URL(origin).host,
    key,
    keyLocation,
    urlList: urls
  })
});

if (![200, 202].includes(response.status)) {
  const detail = await response.text();
  throw new Error(`IndexNow submission failed (${response.status}): ${detail}`);
}

console.log(`IndexNow accepted the submission request for ${urls.length} sitemap URL(s) on ${origin} (HTTP ${response.status}).`);
console.log("Acceptance is not a guarantee that search engines will crawl or index every URL.");
