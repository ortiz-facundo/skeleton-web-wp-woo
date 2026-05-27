THEME_DIR = wp-content/themes/skeleton

up:
	docker compose up -d

down:
	docker compose down

build:
	docker compose build

shell:
	docker compose exec wordpress bash

logs:
	docker compose logs -f

install: up
	@cd $(THEME_DIR) && npm install
	@docker compose run --rm wp-cli plugin install woocommerce --activate

theme-build:
	@cd $(THEME_DIR) && npx webpack --mode production

theme-watch:
	@cd $(THEME_DIR) && npx webpack --watch --mode development

seed:
	@bash bin/seed.sh

test:
	@bash bin/test.sh

db-reset:
	@docker compose run --rm wp-cli db reset --yes

status:
	@docker compose ps --format "table {{.Name}}\t{{.Status}}" 2>/dev/null; \
	code=$$(curl -so /dev/null -w "%{http_code}" http://localhost:8080 2>/dev/null || echo "000"); \
	echo "WordPress: $$code"

.PHONY: up down build shell logs install theme-build theme-watch seed db-reset status
