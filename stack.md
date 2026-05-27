# Stack - skeleton-web-wp-woo

Reproducible WordPress + WooCommerce foundation with Tailwind CSS, containerised via Docker.

---

## Stack

| Component | Technology | Notes |
|-----------|-----------|-------|
| CMS | WordPress | latest, PHP 8.2 |
| E-commerce | WooCommerce | latest, managed via wp-cli |
| Theme | Custom block theme | Tailwind CSS for styles |
| CSS | Tailwind CSS 3.x | via PostCSS + Webpack |
| Bundler | Webpack 5 | asset build pipeline |
| DB | MySQL 8.0 | persistent volume |
| CLI | wp-cli | all WordPress management |
| Container | Docker Compose | service orchestration |
| Automation | Make | common task shortcuts |

---

## Docker Services

### wordpress

| Key | Value |
|-----|-------|
| Image | `wordpress:php8.2` |
| Port | `8080:80` |
| Env | from `.env` |
| Mounts | `./wp-content/themes/skeleton` -> `/var/www/html/wp-content/themes/skeleton` |

### mysql

| Key | Value |
|-----|-------|
| Image | `mysql:8.0` |
| Port | `3306:3306` |
| Env | from `.env` |
| Mounts | `mysql-data` named volume |

### wp-cli

Uses the `wordpress:cli` image. Runs commands against the WordPress container via:
```
docker compose run --rm wp-cli <command>
```

---

## Project Structure

```
skeleton-web-wp-woo/
├── docker-compose.yml
├── Makefile
├── stack.md
└── wp-content/
    └── themes/
        └── skeleton/
            ├── package.json
            ├── webpack.config.js
            ├── tailwind.config.js
            ├── postcss.config.js
            ├── style.css
            ├── index.php
            ├── functions.php
            └── theme.json
```

Theme files live directly in `wp-content/themes/skeleton/`, mounted into the container. No extra build step between source and runtime - changes reflect immediately.

---

## Makefile

| Target | Action |
|--------|--------|
| `make up` | `docker compose up -d` |
| `make down` | `docker compose down` |
| `make build` | rebuild images |
| `make shell` | bash into WordPress container |
| `make logs` | follow container logs |
| `make install` | npm install + wp plugin install woocommerce --activate |
| `make theme-build` | webpack build (Tailwind compile) |
| `make theme-watch` | webpack --watch |
| `make db-reset` | wp db reset --yes |

---

## Quick Start

```bash
cp .env.example .env
make up
make install
make theme-build
```

Visit `http://localhost:8080` to finish the WordPress setup.

---

## Harness Driven Development

Will be defined in a separate specification after the stack is stable - an agent orchestration layer with autonomous workers.
