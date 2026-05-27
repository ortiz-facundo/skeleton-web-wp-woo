#!/bin/bash
set -euo pipefail

WP="docker compose run --rm wp-cli"

echo "==> Seeding WooCommerce sample data"

echo ""
echo "  -> Installing WooCommerce pages..."
$WP wc tool run install_pages --user=admin 2>/dev/null || true

echo ""
echo "  -> Creating product categories..."
CLOTHING_ID=$($WP term list product_cat --slug=clothing --field=term_id 2>/dev/null || true)
if [ -z "$CLOTHING_ID" ]; then
  CLOTHING_ID=$($WP term create product_cat "Clothing" --slug=clothing \
    --description="Apparel and fashion items" --porcelain)
  echo "    Created category: Clothing (ID $CLOTHING_ID)"
else
  echo "    Already exists: Clothing (ID $CLOTHING_ID)"
fi

ACCESSORIES_ID=$($WP term list product_cat --slug=accessories --field=term_id 2>/dev/null || true)
if [ -z "$ACCESSORIES_ID" ]; then
  ACCESSORIES_ID=$($WP term create product_cat "Accessories" --slug=accessories \
    --description="Bags, jewelry and more" --porcelain)
  echo "    Created category: Accessories (ID $ACCESSORIES_ID)"
else
  echo "    Already exists: Accessories (ID $ACCESSORIES_ID)"
fi

HOME_ID=$($WP term list product_cat --slug=home-living --field=term_id 2>/dev/null || true)
if [ -z "$HOME_ID" ]; then
  HOME_ID=$($WP term create product_cat "Home & Living" --slug=home-living \
    --description="Home decor and lifestyle items" --porcelain)
  echo "    Created category: Home & Living (ID $HOME_ID)"
else
  echo "    Already exists: Home & Living (ID $HOME_ID)"
fi

echo ""
echo "  -> Creating products..."

product_exists() {
  $WP post list --post_type=product --name="$1" --format=ids 2>/dev/null | grep -q .
}

create_product() {
  local name="$1"
  local price="$2"
  local cat_id="$3"
  local desc="$4"
  local short="$5"

  if product_exists "$(echo "$name" | tr '[:upper:]' '[:lower:]' | sed 's/ /-/g')"; then
    echo "    Already exists: $name"
    return
  fi

  $WP wc product create \
    --name="$name" \
    --type=simple \
    --regular_price="$price" \
    --categories="[{\"id\":$cat_id}]" \
    --description="$desc" \
    --short_description="$short" \
    --manage_stock=true \
    --stock_quantity=50 \
    --user=admin \
    --porcelain > /dev/null 2>&1 || {
    echo "    [fallback] Creating product via post meta..."
    local pid
    pid=$($WP post create \
      --post_type=product \
      --post_title="$name" \
      --post_content="$desc" \
      --post_excerpt="$short" \
      --post_status=publish \
      --porcelain)
    $WP post meta set "$pid" _price "$price" 2>/dev/null
    $WP post meta set "$pid" _regular_price "$price" 2>/dev/null
    $WP post meta set "$pid" _stock_status instock 2>/dev/null
    $WP post meta set "$pid" _manage_stock yes 2>/dev/null
    $WP post meta set "$pid" _stock 50 2>/dev/null
    $WP post term set "$pid" product_cat "$cat_id" 2>/dev/null
  }
  echo "    Created product: $name (\$$price)"
}

create_product "Classic T-Shirt" "29.99" "$CLOTHING_ID" \
  "A comfortable classic t-shirt made from 100% organic cotton. Features a relaxed fit and reinforced seams for lasting wear." \
  "Premium organic cotton tee"

create_product "Slim Fit Chinos" "59.99" "$CLOTHING_ID" \
  "Modern slim-fit chino pants crafted from stretch cotton twill. Perfect for both casual and smart-casual occasions." \
  "Stretch cotton twill chinos"

create_product "Wool Blend Beanie" "24.99" "$ACCESSORIES_ID" \
  "A warm wool-blend beanie with a soft fleece lining. Ideal for cold weather outings." \
  "Soft fleece-lined winter beanie"

create_product "Canvas Tote Bag" "34.99" "$ACCESSORIES_ID" \
  "Heavy-duty canvas tote bag with reinforced handles and an interior pocket. Holds up to 15kg." \
  "Durable canvas everyday tote"

create_product "Scented Soy Candle" "18.99" "$HOME_ID" \
  "Hand-poured soy wax candle with notes of vanilla and cedarwood. Burns for up to 40 hours." \
  "Vanilla cedarwood soy candle (40h burn)"

create_product "Ceramic Plant Pot" "22.99" "$HOME_ID" \
  "Minimalist matte ceramic plant pot with drainage hole and bamboo saucer. Fits 6-inch nursery pots." \
  "Matte ceramic pot with bamboo saucer"

echo ""
echo "  -> Creating navigation menu..."
MENU_ID=$($WP menu list --format=ids 2>/dev/null || true)
if [ -z "$MENU_ID" ]; then
  MENU_ID=$($WP menu create "Primary" --porcelain)
  SHOP_ID=$($WP post list --post_type=page --name=shop --format=ids 2>/dev/null || true)
  CART_ID=$($WP post list --post_type=page --name=cart --format=ids 2>/dev/null || true)
  HOME_ID_PAGE=$($WP post list --post_type=page --name=home --format=ids 2>/dev/null || echo "")

  if [ -n "$SHOP_ID" ]; then
    $WP menu item add-post "$MENU_ID" "$SHOP_ID" 2>/dev/null || true
  fi
  if [ -n "$CART_ID" ]; then
    $WP menu item add-post "$MENU_ID" "$CART_ID" 2>/dev/null || true
  fi
  $WP menu location assign "$MENU_ID" primary 2>/dev/null || true
  echo "    Created \"Primary\" menu with Shop and Cart links"
else
  echo "    Already exists: Primary menu"
fi

echo ""
echo "  -> Setting homepage to Shop..."
CURRENT_LAYOUT=$($WP option get show_on_front 2>/dev/null || echo "posts")
if [ "$CURRENT_LAYOUT" != "page" ]; then
  SHOP_PAGE=$($WP post list --post_type=page --name=shop --format=ids 2>/dev/null || true)
  if [ -n "$SHOP_PAGE" ]; then
    $WP option update show_on_front page 2>/dev/null
    $WP option update page_on_front "$SHOP_PAGE" 2>/dev/null
    echo "    Homepage set to Shop"
  fi
else
  echo "    Already set to a static page"
fi

echo ""
echo "==> Seed complete!"
echo "    Visit http://localhost:8080 to see the sample products."
