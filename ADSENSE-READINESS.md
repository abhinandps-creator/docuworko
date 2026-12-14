# DocuWorko AdSense readiness checklist

This checklist records repository-controlled safeguards. It is not a promise of Google approval.

## Implemented in the site build

- The publisher declaration is present in root `ads.txt`: `google.com, pub-0162609664782344, DIRECT, f08c47fec0942fa0`.
- The privacy policy includes a disclosure that Google and advertising partners may use cookies, web beacons, IP addresses and other identifiers, with links to Google's partner-site data explanation and Ads Settings.
- The privacy policy is published at the canonical `/privacy-policy/` URL.
- Exactly one AdSense loader is present in the document head on the homepage, tool pages, PDF-chat page, About, Contact, Privacy, Terms, and all guide pages. The publisher-verification meta tag is present on the homepage and policy/support pages; the loader is the verification mechanism on the remaining routes. The 404 response remains excluded.
- The unrelated `/zeroupload/` subtree is a separate product/domain and is not tagged with DocuWorko's publisher code.
- The build checks the publisher declaration and confirms the advertising disclosure exists. Verify the deployed HTML for the homepage and representative tool, guide, and policy routes after publishing.
- No ad units are placed beside tool controls, upload/select/download actions, navigation, or private document workflows by this build.

## Owner actions required in Google AdSense

1. Add and verify `docuworko.online` in the publisher's own AdSense account.
2. Confirm the publisher account, payee identity, address, tax and payment details are accurate.
3. Copy the exact verification instructions displayed in the account. This repository currently injects publisher code for publisher ID `ca-pub-0162609664782344` on content pages; confirm this is the active account/site code.
4. Review Auto ads settings and exclude app-like/tool routes if Google displays ads in a way that could interfere with document actions.
5. For visitors in the EEA, UK and Switzerland, configure a Google-certified CMP and obtain consent where required before serving personalized ads. Check the account's current consent requirements and supported territories.
6. Review the live site on mobile and desktop. Ensure content is original, substantial, useful, navigable and not overwhelmed by ads or paid placements.
7. Submit the site for review and respond to any policy feedback in the AdSense account.

## Do not claim approval is guaranteed

Google reviews the whole live site and publisher account. It can reject or request changes even when technical checks pass. Approval timing and outcome are controlled by Google, not this repository.

## Pre-submission manual review

- Every advertised tool works and accurately describes its limitations.
- About, Contact, Privacy Policy and Terms are visible and reachable in site navigation/footer.
- Publisher identity and contact details are accurate and consistent.
- No placeholder claims, fabricated testimonials, copied content, misleading buttons, forced redirects, pop-ups or deceptive download controls.
- Ad labels and placements are distinguishable from site navigation and tool actions.
- The privacy policy accurately reflects all analytics, hosting, CDN, advertising, cookie and consent technologies actually enabled.
- Review Core Web Vitals and broken links on the live production domain.
