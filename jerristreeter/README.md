# jerristreeter.com: Home-Stay Pet Care

A Hugo static site, rebuilt from the WordPress export (`jerristreeter.WordPress.2026-12-11.xml`).
It is hosted on GitHub Pages with Cloudflare in front for DNS, SSL and the contact form.

```
jerristreeter/
  hugo.toml              site settings: phone, address, menu, Turnstile key
  content/               the pages (plain Markdown, no dates)
  data/gallery.yaml      photos on the Photos page
  layouts/, assets/css/  the theme
  static/images, forms   photos and PDF forms (filled in by scripts/fetch-media.sh)
  worker/                Cloudflare Worker for the contact form
  deploy/                GitHub Actions workflow (copy to the repo root, see step 2)
  scripts/fetch-media.sh downloads photos and forms from the old site
```

Where the old pages went (old links redirect automatically):

| Old WordPress page | New page |
|---|---|
| HOME-STAY PET CARE for New England (post) | `/` home |
| Where to Start (post) + Making Your Reservations | `/how-to-book/` |
| Pricing and Terms | `/pricing/` |
| 1. Quik-Stay / 2. Leisure-Stay / 3. Club Baron | `/plans/quik-stay/`, `/plans/leisure-stay/`, `/plans/club-baron/` |
| Thanks, Home-Stay!! | `/kind-words/` |
| Our Photo Gallery | `/photos/` |
| (new) | `/contact/` with a form |
| Privacy Policy draft, Checkout, Transaction Results, Your Account | dropped (WordPress leftovers) |

## Preview on your Mac

```sh
brew install hugo
cd jerristreeter
hugo server        # open http://localhost:1313
```

## Manual steps to go live

### 1. Save the photos and forms (do this first, while Bluehost is still up)

```sh
cd jerristreeter
bash scripts/fetch-media.sh
```

Anything it reports as missing shows a paw placeholder. You can grab those from Bluehost's
File Manager (`public_html/wp-content/uploads`) and drop them into `static/images/` or
`static/forms/` with the names the script uses.

### 2. GitHub

1. Commit `jerristreeter/` to your repository (the workflow assumes the site lives in a top-level `jerristreeter/` folder).
2. Copy `jerristreeter/deploy/jerristreeter-pages.yml` to `.github/workflows/jerristreeter-pages.yml` at the **repo root**. GitHub only reads workflows from there. It only runs when files under `jerristreeter/` change.
3. Repository **Settings → Pages → Build and deployment → Source: GitHub Actions**.
4. Push to `main` (or run the workflow by hand from the Actions tab).
5. **Settings → Pages → Custom domain**: `jerristreeter.com`. Tick **Enforce HTTPS** once it is offered.
6. Recommended: verify the domain under your GitHub account's **Settings → Pages → Verified domains**, so nobody else can claim it.

Note: a repository has one GitHub Pages site. If another project in the same repo also needs
Pages, it will need its own repository (or Cloudflare Pages).

### 3. Cloudflare (free plan)

1. **Add a site** → `jerristreeter.com`. Cloudflare imports the current DNS records.
2. **Keep any email records** (MX, TXT/SPF, DKIM) if your mom has an `@jerristreeter.com` mailbox. If that mailbox lives on Bluehost, move it first (Cloudflare Email Routing can forward to Gmail for free).
3. Replace the website records:
   - `A  @  185.199.108.153`, `185.199.109.153`, `185.199.110.153`, `185.199.111.153`
   - `AAAA @ 2606:50c0:8000::153`, `2606:50c0:8001::153`, `2606:50c0:8002::153`, `2606:50c0:8003::153`
   - `CNAME www <your-github-username>.github.io`
   - Start these as **DNS only** (grey cloud) so GitHub can issue its certificate. After GitHub shows the certificate and Enforce HTTPS is on, switch them to **Proxied** (orange cloud).
4. **SSL/TLS → Overview: Full (strict)**. Turn on **Always Use HTTPS**.

### 4. Bluehost

1. In Bluehost's domain manager, change the nameservers for `jerristreeter.com` to the two Cloudflare gives you. Propagation takes from minutes to a day.
2. Once the site loads from GitHub through Cloudflare, transfer the domain registration away from Bluehost (Cloudflare Registrar sells at cost): unlock the domain at Bluehost, get the EPP/auth code, then start the transfer in Cloudflare → **Domain Registration → Transfer**. Turn off any Bluehost privacy add-on first if it blocks the transfer.
3. When the transfer completes and email is moved, cancel the Bluehost hosting plan.

### 5. Contact form (Cloudflare Worker)

The form on `/contact/` posts to `/api/contact`; the Worker in `worker/` answers that path
(it is routed on the domain, so it only works once the site is proxied through Cloudflare).
Until then, visitors still see the phone number everywhere.

1. **Turnstile** (Cloudflare dashboard → Turnstile → Add widget, hostname `jerristreeter.com`). Put the **site key** in `hugo.toml` (`turnstileSiteKey`). Keep the **secret key** for step 4.
2. **Email Service**: onboard `jerristreeter.com` for sending (Cloudflare dashboard → Email → Email Sending) and add/verify your mom's address as a destination.
3. In `worker/wrangler.toml` replace both `REPLACE_WITH_JERRIS_EMAIL` with her address.
4. Deploy:
   ```sh
   cd jerristreeter/worker
   npm install
   npx wrangler login
   npx wrangler secret put TURNSTILE_SECRET
   npx wrangler deploy
   ```

## Editing content later

Each page is a Markdown file in `content/`. Change the text, commit, push; the site rebuilds
in about a minute. Phone number and address live in `hugo.toml`.
