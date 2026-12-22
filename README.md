# Shithi Roy — Flutter portfolio

A responsive Flutter Web portfolio for Shithi Roy. The site includes a slate-sage and teal theme, project case studies, screenshot gallery, services, skills, experience, education, a generated PDF CV, and direct contact links.

## Run locally

```sh
flutter pub get
flutter run -d chrome
```

## Validate and build

```sh
flutter analyze
flutter test
flutter build web --release --base-href /shithi-portfolio/ --dart-define=CONTACT_API_URL=https://YOUR_WORKER_URL/contact
```

The GitHub Pages workflow uses the same base path. Do not change it unless the repository path changes.

## Content and contact

Project details are stored in `lib/data/projects.dart`; the case study layout is in `lib/sections/project_case_study.dart`. MediFamily AI is listed with limited information because no confirmed details or screenshots are currently in the repository. Add verified content and assets before publishing a full case study. Project demonstration links use the existing Google Drive URLs.

The contact form POSTs to a Cloudflare Worker relay and shows inline delivery feedback. The visitor's name, email, and message are sent as plain text to `shithi.roysis@gmail.com`; the sender's address is set as Reply-To. The Email contact card still opens a `mailto:` link.

## Contact relay setup

The relay source is in `contact_worker/`. It needs a Resend API key and a sender address on a verified sending domain. No email credential is compiled into Flutter Web.

1. Install the Worker tooling: `cd contact_worker && npm install`.
2. For local Worker development, copy `.dev.vars.example` to `.dev.vars` and replace both placeholder values. Run `npm run dev` and point Flutter at its `/contact` URL. Add your local Flutter origin to `ALLOWED_ORIGINS` in `wrangler.jsonc` for local testing; leave the production origin in place.
3. For production, run `npm run deploy` to create the Worker. Then set `RESEND_API_KEY` and `MAIL_FROM` as Cloudflare Worker secrets using `npx wrangler secret put RESEND_API_KEY` and `npx wrangler secret put MAIL_FROM`. Set `MAIL_FROM` to an address on your verified Resend domain.
4. Set the GitHub repository Actions variable `CONTACT_API_URL` to the deployed Worker URL ending in `/contact`. The Pages build requires this variable. The Worker allows requests from `https://shithi498.github.io` by default; update `ALLOWED_ORIGINS` if the site moves to another origin.

The Worker checks the origin, validates input and the honeypot, limits body size and message length, and applies Cloudflare rate-limit bindings before calling Resend. It sends plain text only. Run `npm test` in `contact_worker/` to test the relay without sending real email. A successful relay response confirms the email provider accepted the message; verify inbox delivery after configuring the provider.

The Download CV button preserves the generated PDF in `lib/sections/resume_viewer.dart`. The repository has no standalone CV PDF asset. The resume source and on-page education/employment data contain different date precision; confirm dates before editing them.
