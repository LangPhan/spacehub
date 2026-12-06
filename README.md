# SpaceHub — Coworking & Event Space Booking Platform

**SpaceHub** is a production-structured **Ruby on Rails 8.1 + MySQL 8 + Redis/Sidekiq + Bootstrap 5 + React 18 Islands** marketplace designed to showcase end-to-end full-stack Rails engineering for Singapore & Southeast Asia workspace bookings.

---

## Architecture Overview

```
Browser (Bootstrap 5 ERB + React 18 Islands + Chartkick)
   │
   ├── HTML / Turbo / REST JSON (/api/v1/*)
   ▼
Rails 8.1 + Puma (MVC + Service Objects + SQL Query Objects + CanCanCan)
   │
   ├──► MySQL 8.0 (Foreign Keys, Composite Indexes, Row Locking via with_lock)
   ├──► Redis 7 (Fragment/Query Caching + Sidekiq Job Broker)
   │       └──► Sidekiq Workers (Booking Emails, Stale Booking Expiry, KPI Digest)
   ├──► CarrierWave + MiniMagick + Fog-AWS (S3 in production, Local File fallback)
   ├──► Geocoder (Haversine proximity search & coordinate resolution)
   ├──► Stripe Checkout + Signed Webhook Verification (with Local Demo Mode)
   └──► Lograge (Structured JSON logging) & Capistrano + Puma Deployment
```

---

## Technical Highlights & Stack Coverage

| Area | Implementation in SpaceHub |
| :--- | :--- |
| **Core Rails 8.1 MVC** | RESTful & namespaced routes (`host/`, `admin/`, `api/v1/`, `webhooks/`), concerns (`Paginatable`), view helpers, reusable ERB partials (`_space_card`, `_kpi_card`, `_analytics_charts`). |
| **Frontend & React Islands** | Bootstrap 5 SCSS (`cssbundling-rails`), ES6+ modules, and 2 React 18 Islands (`SpaceExplorer` & `BookingCalculator`) bundled via `esbuild` (`jsbundling-rails`). |
| **SQL & MySQL 8 Optimization** | Composite indexes (`[status, city, category]`, `[space_id, status, start_time, end_time]`), counter caches (`bookings_count`), `with_lock` concurrency guard against double-booking, `HAVING COUNT(DISTINCT ...)` multi-amenity filtering, `includes` N+1 elimination (verified with Bullet). |
| **Authentication & RBAC** | `Devise` authentication (`Customer`, `Host`, `Admin`) + `CanCanCan` `Ability` authorization rules enforced across HTML & JSON endpoints. |
| **Rails Ecosystem Gems** | `Pagy` (Bootstrap nav + API metadata), `Chartkick` + `Groupdate` (analytics dashboards), `CarrierWave` + `MiniMagick` + `Fog-AWS`, `Geocoder`, `Lograge`, `Stripe`, `Sidekiq` + `Redis`. |
| **Security, SEO & Accessibility** | Brakeman static analysis, signed Stripe webhooks (`Stripe::Webhook.construct_event`), friendly slugs, JSON-LD `LocalBusiness`, `/sitemap.xml`, `robots.txt`, skip links, `aria-live` status updates. |
| **Testing, Lint & CI** | RSpec test suite (models, abilities, SQL queries, services, jobs, API requests, webhooks), RuboCop, Brakeman, and GitHub Actions CI. |

---

## Quick Start with Docker Compose

1. **Clone and inspect environment variables**
   ```bash
   cp .env.example .env
   ```

2. **Build containers & compile frontend bundles**
   ```bash
   docker compose build
   docker compose up -d db redis
   docker compose run --rm web npm run build
   docker compose run --rm web npm run build:css
   ```

3. **Create, migrate, and seed MySQL 8**
   ```bash
   docker compose run --rm web bundle exec rails db:prepare db:seed
   ```

4. **Start web + Sidekiq**
   ```bash
   docker compose up -d
   ```
   Visit `http://localhost:3000` (or your host IP on port `3000`).

---

## Demo Accounts (Pre-seeded)

| Role | Email | Password | Portal Access |
| :--- | :--- | :--- | :--- |
| **Admin** | `admin@spacehub.io` | `Password123!` | `/admin/dashboard`, `/admin/sidekiq`, user & space moderation |
| **Host** | `host@spacehub.io` | `Password123!` | `/host/dashboard`, CRUD spaces, manage reservations |
| **Customer** | `customer@spacehub.io` | `Password123!` | Browse, calculate pricing, checkout, review spaces |

> **Zero-Secret Demo Mode**: If `STRIPE_SECRET_KEY` or `AWS_ACCESS_KEY_ID` are omitted, checkout runs via an interactive Simulated Stripe Checkout page (triggering the exact idempotent `ConfirmPaymentService` + Sidekiq `BookingConfirmationJob` pipeline) and uploads store locally via CarrierWave.

---

## Running Tests & Quality Checks

```bash
# Run full RSpec test suite
docker compose run --rm -e RAILS_ENV=test web bundle exec rails db:prepare
docker compose run --rm -e RAILS_ENV=test web bundle exec rspec --format documentation

# Lint & Security scans
docker compose run --rm web bundle exec rubocop
docker compose run --rm web bundle exec brakeman --no-pager -q
```

---

## RESTful API v1 Reference

- `GET /api/v1/health` — Database & Redis liveness check
- `GET /api/v1/spaces?city=Singapore&lat=1.2834&lng=103.8607&radius=5` — Filtered + geo-radius search with Pagy pagination metadata
- `GET /api/v1/spaces/:slug` — Space details
- `POST /api/v1/spaces/:slug/price_preview` — Live availability & SGD pricing breakdown
- `GET /api/v1/bookings` / `POST /api/v1/bookings` / `PATCH /api/v1/bookings/:id/cancel` — Authenticated via session cookie or `Authorization: Bearer <api_token>`
- `POST /webhooks/stripe` — Signed Stripe webhook endpoint (`checkout.session.completed`)

---

## Production Deployment (Capistrano + Puma + Sidekiq)

Deployment manifests are configured under `Capfile`, `config/deploy.rb`, `config/deploy/staging.rb`, and `config/deploy/production.rb`:

```bash
bundle exec cap staging deploy
bundle exec cap production deploy
```
