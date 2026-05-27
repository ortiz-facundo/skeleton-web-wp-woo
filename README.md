# Skeleton Web WP Woo

Reproducible WordPress + WooCommerce foundation with **Tailwind CSS**, containerised via Docker, designed as the base for a **Harness Driven Development** workflow.

## Requirements

- Docker + Docker Compose
- Node.js 18+

## Quick Start

```bash
cp .env.example .env
make up
make install       # npm install + WooCommerce activation
make theme-build   # compile Tailwind CSS
make seed          # sample products, categories, pages
```

Visit `http://localhost:8080` — admin: `admin` / `admin`.

## Commands

| `make ...` | What it does |
|------------|-------------|
| `up` / `down` | Start / stop containers |
| `shell` | Bash into WordPress container |
| `install` | npm install + activate WooCommerce |
| `theme-build` | Webpack production build (Tailwind) |
| `theme-watch` | Webpack watch mode |
| `seed` | Populate sample data (6 products, 3 categories) |
| `test` | Run 13 smoke tests |
| `status` | Container + HTTP health check |
| `db-reset` | Drop WordPress database |

## Development Loop

```
1. Edit wp-content/themes/skeleton/  (PHP, Tailwind source)
2. make theme-watch                  (auto-rebuilds on change)
3. Refresh browser at localhost:8080 (bind mount = live)
```

## Smoke Tests

`make test` runs 13 assertions covering containers, HTTP 200, theme/WooCommerce active, products, pages, and menu. No test framework required.

## Stack

| Service | Image / Tool | Purpose |
|---------|-------------|---------|
| WordPress | `wordpress:php8.2` | CMS |
| MySQL | `mysql:8.0` | Database |
| wp-cli | `wordpress:cli` | Management commands |
| Theme | Custom block theme | Tailwind CSS + `theme.json` |
| Bundler | Webpack 5 + PostCSS | Compiles `src/input.css` to `assets/style.css` |

## Structure

```
├── docker-compose.yml
├── Makefile
├── .env / .env.example
├── bin/
│   ├── seed.sh               # idempotent sample data seeder
│   └── test.sh               # smoke test suite
├── stack.md                  # full stack reference
└── wp-content/themes/skeleton/
    ├── src/input.css          # Tailwind entry point
    ├── assets/                # compiled CSS (gitignored)
    ├── style.css              # theme header (metadata)
    ├── index.php              # entry template
    ├── functions.php          # enqueue + theme support
    └── theme.json             # block theme settings
```

## Harness Engineering

Agent orchestration layer to be defined in a separate specification after the stack is stable.
