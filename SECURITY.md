# Security policy

## Supported versions

Only the latest release gets security fixes.

## Reporting a vulnerability

**Please don't open a public issue.** Report it privately from this repository's **Security** tab, with **Report a vulnerability**. Include the version, the link or steps that trigger the problem, and what an attacker could do with it.

You'll be told whether the report is accepted, and credited in the release notes if you'd like.

## What to know when using this package

- Showing a preview **contacts the linked site** from the user's device, which reveals their IP address. If links can come from people the user doesn't trust, let the user turn previews off.
- Only `http` and `https` links are loaded or opened.
- The title, image and icon come from the linked site, so they can be misleading. The card always shows the site's host next to them.
- Previews are kept in memory only, never written to disk by this package.
