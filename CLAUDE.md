alsoq# Webovat: web for selling web development services

- **Brand:** Webovat
- **Domain:** webovat.cz
- **Operator:** Patrik Smuda (živnostník). The footer must show name, sídlo, IČO and
  "Fyzická osoba zapsaná v živnostenském rejstříku" (§435 občanský zákoník);
  the owner fills in these details.

A Czech-language presentation website for the owner's own web development services.
It advertises website creation, shows the price list, and collects enquiries
through a contact form that sends an email.

## Stack
- Ruby on Rails 8.1, Ruby 3.3.11
- Frontend: Rails views (ERB) + Hotwire (Turbo, Stimulus), importmap. **No React.**
- Emails: Action Mailer + Resend API (gem `resend`, delivery method `:resend`).
  The API key lives in Rails credentials (`resend.api_key`), never in code.
- Background jobs: Solid Queue (`deliver_later`)
- Deploy: Kamal to a VPS

## Pages (3)
1. **Služby a ceník** (`/`): services and the price list
2. **Tvorba webu** (`/tvorba-webu`): how working together goes, step by step
3. **Kontakt** (`/kontakt`): contact form, emailed to patrik.smuda@seznam.cz

## Price list (all prices "od")
- Website (one page): **od 5 490 Kč**, **dodání do týdne** (badge on the main price card)
- Each additional page: **od 1 500 Kč**
- Hosting + domain: **100–400 Kč / month**, depending on the size of the site
- Additional features (API integration, payments, bookings, accounting/CRM link, custom
  features): **"dle náročnosti požadavku"**, shown as a wide dashed card below the 3 price cards
- **Free consultation and website design before payment**: the main selling point

Included in the price:
- Domain registration, hosting setup and 1 email mailbox
- Responsive design for all devices
- SEO optimisation, meta title / description
- Google Search Console and XML sitemap
- An llms.txt file for AI tools
- HTTPS and website security
- Contact form (mailer)
- Basic text and photo edits
- Gallery, references or FAQ as sections

## Working process (Tvorba webu page)
1. The client gets in touch
2. We create a design based on their vision
3. If they like it, we continue
4. At each milestone we check with the client that it fits their plans

## Contact form
- Fields: name, email, phone (optional), message
- Spam protection: honeypot field + Rails `rate_limit` on create
- No database table; the form is an ActiveModel object
- The email has `reply_to` set to the client's address

## Design: "Terminál pro lidi" (chosen 2026-12-10)
Reference: `design/previews/n-terminal-lidi.html` (the other files in `design/` are rejected drafts).
Idea: a developer's terminal look, but every text is plain Czech for non-tech customers.
"Technika je moje starost. Vy dostanete hotový web."

- **Fonts:** Figtree (headings 800, body 400–600) + IBM Plex Mono (labels, tags, terminal)
- **Colours:**
  - background `#F7F6F2`, cards `#FFFFFF` with border `#E2E0D8`
  - text `#1A1C1E`, secondary text `#4A4E55` / `#5B6066`
  - green accent `#00A866` (decorative, ticks, borders)
  - **buttons with white text: `#00875A`** (`#00A866` fails WCAG contrast with white text)
  - tag: text `#00875A` on `#E3F4EC`
  - terminal window `#16181B`, text `#E6E6E1`, green `#00C27A`, comments `#7A828E`
- **Components:** terminal window with ✓ lines and a blinking cursor; mono "tags" above headings
  (`ceník`, `postup`); white cards with radius 16px; the main price card has a green border;
  the "included" list explains each item in plain words ("HTTPS — zámeček v prohlížeči").
- **Voice:** first person singular ("já"): "ukážu vám", "ověřím". Plain Czech, no jargon
  without an explanation.

## Implementation (built 2026-12-10)

### Routes
| URL | Controller#action | View |
|---|---|---|
| `/` | `pages#services` | `app/views/pages/services.html.erb` |
| `/tvorba-webu` | `pages#process_page` (not `process`: that name is reserved in Rails) | `app/views/pages/process_page.html.erb` |
| `/ochrana-osobnich-udaju` | `pages#privacy` | `app/views/pages/privacy.html.erb` (GDPR text from the owner; reachable only via the footer + form links, not in nav/sitemap) |
| `GET /kontakt` | `contacts#new` | `app/views/contacts/new.html.erb` (+ `_field.html.erb`) |
| `POST /kontakt` | `contacts#create` | redirects to `/kontakt/odeslano` |
| `/kontakt/odeslano` | `contacts#sent` | thank-you page (`noindex`) |
| `/sitemap.xml` | `sitemaps#show` | `app/views/sitemaps/show.xml.builder` |
| `/up` | Rails health check | |

### Key files
- `app/assets/stylesheets/application.css`: the whole design. CSS variables in `:root`, then
  sections (header, terminal, pricing, steps, form, footer). Plain CSS, no Tailwind.
- `app/assets/fonts/`: self-hosted Figtree (variable) + IBM Plex Mono 400/500/600,
  latin + latin-ext (Czech). No Google Fonts, for GDPR.
- `app/views/layouts/application.html.erb`: `<head>` SEO (title, description, canonical, og),
  header nav, footer with the legal details. Pages set `content_for :title` / `:description`.
- `app/helpers/application_helper.rb`: `nav_link` marks the active page with `aria-current="page"`.
  `local_business_json_ld` = schema.org data (address, area, price) on `/`: update it when prices
  or the address change.
- Local SEO: "Ostrava" is in the `/` title, description, one hero sentence and the footer. Keep it to that, no hidden text.
- `app/models/contact_request.rb`: ActiveModel form object (not in the DB), validations,
  whitespace trimming in setters (ActiveModel has no `normalizes`), honeypot `website` → `spam?`.
- `app/controllers/contacts_controller.rb`: `rate_limit` 5 per 10 min, honeypot → fake success,
  `ContactMailer...deliver_later`.
- `app/mailers/contact_mailer.rb`: sends to `patrik.smuda@seznam.cz`, `reply_to` = customer.
  HTML + text templates in `app/views/contact_mailer/`.
- `config/locales/cs.yml`: Czech validation messages (shown per field in the form).
- `public/llms.txt`, `public/robots.txt`: SEO/AI files. Update `llms.txt` when prices change.

### Email setup
- **development:** `delivery_method = :file`, so emails are saved to `tmp/mails/`, nothing is sent.
- **test:** `:test`.
- **production:** `:resend`. API key in credentials (`config/initializers/resend.rb`).
- Resend limits: `ContactMailer` uses `ContactDeliveryJob` (`app/jobs/`), which retries on 429
  (quota / rate limit, waits `retry-after` or 1 h, ~2 days) and 5xx, and fails at once on
  400/401/404/422. Enquiries are not in the DB, so the job is the only copy: never use `discard_on`.
- Sender: `credentials.resend.from`, falling back to `onboarding@resend.dev` until the domain is verified.

### Decisions
- GDPR: **no consent checkbox** on the form. The legal basis is pre-contractual steps
  (čl. 6/1 b) and legitimate interest (6/1 f), so an information notice is enough. Only
  necessary cookies are used, so there is no cookie banner. If analytics are added, a banner is needed.
- `allow_browser versions: :modern` was **removed** from `ApplicationController`: a public
  business site must work on older phones and browsers.
- Default locale `:cs`, time zone `Prague`.
- Turbo is on, and the form uses it (`data-turbo-submits-with="Odesílám…"`). No custom JS needed.

### Commands
- `bin/dev`: run locally at http://localhost:3000
- `bin/rails test`: tests (models, mailer, controllers)
- `bin/rubocop` and `bin/brakeman`: style and security checks (both clean)
- `python3 design/build_index.py`: rebuild the overview of the design drafts in `design/previews/`

### TODO (owner)
- [x] IČO and sídlo filled in (footer + privacy page).
- [ ] Privacy page text was supplied by the owner: keep it word for word unless asked to change it.
- [ ] Resend: create an API key, verify the domain webovat.cz, then `bin/rails credentials:edit`
      → `resend: { api_key: ..., from: "Webovat <formular@webovat.cz>" }`.
- [ ] Register the domain webovat.cz.
- [ ] Deploy (Kamal): fill in the server in `config/deploy.yml`.
- [ ] After launch: Google Business Profile, Firmy.cz, Search Console + Seznam Webmaster (submit the sitemap).
- [ ] Optional: a portfolio/references section once there are real projects.

## Rules
- **All content and UI is in Czech** (`lang="cs"`, `default_locale = :cs`), with correct diacritics.
- **The design must not look generic or AI-made**: no purple gradients, no generic
  "🚀 Boost your business" copy, no three identical cards with icons, no Inter.
  The style follows reference sites supplied by the owner.
- Prices and services come only from this file or from the owner. Never make them up.
- **Git is handled by the owner.** Don't create branches, commit or push unless asked.
