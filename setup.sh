#!/usr/bin/env bash
set -euo pipefail

WP_URL="${WP_URL:-http://localhost:8080}"
WP_TITLE="${WP_TITLE:-Loja Teste}"
WP_ADMIN_USER="${WP_ADMIN_USER:-admin}"
WP_ADMIN_PASS="${WP_ADMIN_PASS:-admin123}"
WP_ADMIN_EMAIL="${WP_ADMIN_EMAIL:-admin@example.com}"

echo "==> Esperando o WordPress subir..."
sleep 10

echo "==> Instalando WP core (via wp-cli dentro do container)"
docker exec -u 33:33 woo_wpcli wp core install \
  --url="${WP_URL}" \
  --title="${WP_TITLE}" \
  --admin_user="${WP_ADMIN_USER}" \
  --admin_password="${WP_ADMIN_PASS}" \
  --admin_email="${WP_ADMIN_EMAIL}" \
  --skip-email

echo "==> Instalando e ativando tema Astra"
docker exec -u 33:33 woo_wpcli wp theme install astra --activate

echo "==> Instalando plugins essenciais"
docker exec -u 33:33 woo_wpcli wp plugin install \
  woocommerce \
  elementor \
  wordpress-seo \
  wp-super-cache \
  wordfence \
  woocommerce-mercadopago \
  woocommerce-correios \
  --activate

echo "==> Gerando páginas do WooCommerce (Loja, Carrinho, Checkout, Minha Conta)"
docker exec -u 33:33 woo_wpcli wp wc tool run create_pages --user=${WP_ADMIN_USER} || true

echo "==> Definindo página inicial como 'Loja' e criando 'Home' personalizada"
docker exec -u 33:33 woo_wpcli wp post create --post_type=page --post_title="Home" --post_status=publish
HOME_ID=$(docker exec -u 33:33 woo_wpcli wp post list --post_type=page --fields=ID,post_title | awk '/Home$/ {print $1}' | tail -n1)
docker exec -u 33:33 woo_wpcli wp option update show_on_front page
docker exec -u 33:33 woo_wpcli wp option update page_on_front $HOME_ID

echo "==> Criando dois produtos simples de exemplo"
# Produto 1
PID1=$(docker exec -u 33:33 woo_wpcli wp post create --post_type=product --post_title="Camisa Fitness" --post_status=publish --porcelain)
docker exec -u 33:33 woo_wpcli wp post meta set $PID1 _visibility "visible" || true
docker exec -u 33:33 woo_wpcli wp post meta set $PID1 _regular_price "79.90"
docker exec -u 33:33 woo_wpcli wp post meta set $PID1 _price "79.90"
docker exec -u 33:33 woo_wpcli wp term create product_cat "Vestuário" || true
CAT_ID=$(docker exec -u 33:33 woo_wpcli wp term list product_cat --field=term_id | head -n1)
docker exec -u 33:33 woo_wpcli wp term relationship add $PID1 product_cat $CAT_ID

# Produto 2
PID2=$(docker exec -u 33:33 woo_wpcli wp post create --post_type=product --post_title="Shorts Esportivo" --post_status=publish --porcelain)
docker exec -u 33:33 woo_wpcli wp post meta set $PID2 _visibility "visible" || true
docker exec -u 33:33 woo_wpcli wp post meta set $PID2 _regular_price "59.90"
docker exec -u 33:33 woo_wpcli wp post meta set $PID2 _price "59.90"
docker exec -u 33:33 woo_wpcli wp term relationship add $PID2 product_cat $CAT_ID

echo "==> Limpando caches e finalizando"
docker exec -u 33:33 woo_wpcli wp cache flush || true

echo
echo "============================="
echo " Site pronto!"
echo " URL: ${WP_URL}"
echo " Admin: ${WP_URL}/wp-admin"
echo " Usuário: ${WP_ADMIN_USER}"
echo " Senha : ${WP_ADMIN_PASS}"
echo "============================="
