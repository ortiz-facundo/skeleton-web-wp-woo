#!/bin/bash
set -euo pipefail

WP="docker compose run --rm wp-cli"
PASS=0
FAIL=0

pass() {
  echo "  [PASS] $1"
  PASS=$((PASS + 1))
}

fail() {
  echo "  [FAIL] $1"
  FAIL=$((FAIL + 1))
}

echo "==> Smoke Tests"
echo ""

echo "--- Containers ---"
if docker compose ps --status=running 2>/dev/null | grep -q "wordpress.*Up"; then
  pass "WordPress container is running"
else
  fail "WordPress container is not running"
fi

if docker compose ps --status=running 2>/dev/null | grep -q "mysql.*healthy"; then
  pass "MySQL container is healthy"
else
  fail "MySQL container is not healthy"
fi

echo ""
echo "--- WordPress ---"
HTTP_CODE=$(curl -so /dev/null -w "%{http_code}" --max-time 5 http://localhost:8080 2>/dev/null || echo "000")
if [ "$HTTP_CODE" = "200" ]; then
  pass "WordPress returns HTTP 200"
else
  fail "WordPress returned HTTP $HTTP_CODE (expected 200)"
fi

WP_VER=$($WP core version --allow-root 2>/dev/null || echo "")
if [ -n "$WP_VER" ]; then
  pass "WordPress core version: $WP_VER"
else
  fail "Could not determine WordPress version"
fi

echo ""
echo "--- Theme ---"
THEME=$($WP theme list --status=active --field=name --allow-root 2>/dev/null || true)
if [ "$THEME" = "skeleton" ]; then
  pass "Skeleton theme is active"
else
  fail "Active theme is '$THEME' (expected 'skeleton')"
fi

CSS_URL=$($WP option get stylesheet --allow-root 2>/dev/null || echo "")
CSS_PATH="wp-content/themes/$CSS_URL/assets/style.css"
if [ -f "$CSS_PATH" ]; then
  pass "Tailwind CSS asset exists"
else
  fail "Tailwind CSS asset missing at $CSS_PATH"
fi

echo ""
echo "--- WooCommerce ---"
WC=$($WP plugin get woocommerce --field=status --allow-root 2>/dev/null || echo "inactive")
if [ "$WC" = "active" ]; then
  WC_VER=$($WP plugin get woocommerce --field=version --allow-root 2>/dev/null || echo "?")
  pass "WooCommerce is active (version $WC_VER)"
else
  fail "WooCommerce is not active"
fi

echo ""
echo "--- Products ---"
PROD_COUNT=$($WP post list --post_type=product --format=count --allow-root 2>/dev/null || echo "0")
if [ "$PROD_COUNT" -gt 0 ] 2>/dev/null; then
  pass "Products found: $PROD_COUNT"
else
  fail "No products found (run 'make seed')"
fi

echo ""
echo "--- WooCommerce Pages ---"
for page in shop cart checkout my-account; do
  PAGE_ID=$($WP post list --post_type=page --name="$page" --format=ids --allow-root 2>/dev/null || true)
  if [ -n "$PAGE_ID" ]; then
    pass "Page '$page' exists (ID $PAGE_ID)"
  else
    fail "Page '$page' is missing"
  fi
done

echo ""
echo "--- Menu ---"
MENU_COUNT=$($WP menu list --format=count --allow-root 2>/dev/null || echo "0")
if [ "$MENU_COUNT" -gt 0 ] 2>/dev/null; then
  pass "Navigation menus found: $MENU_COUNT"
else
  fail "No navigation menus found"
fi

echo ""
echo "==> Results: $PASS passed, $FAIL failed"

[ "$FAIL" -eq 0 ]
