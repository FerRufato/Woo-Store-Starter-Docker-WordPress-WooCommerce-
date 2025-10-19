\
@echo off
setlocal enabledelayedexpansion

REM Defaults (can be overridden by passing variables before the call)
if "%WP_URL%"=="" set WP_URL=http://localhost:8080
if "%WP_TITLE%"=="" set WP_TITLE=Loja Teste
if "%WP_ADMIN_USER%"=="" set WP_ADMIN_USER=admin
if "%WP_ADMIN_PASS%"=="" set WP_ADMIN_PASS=admin123
if "%WP_ADMIN_EMAIL%"=="" set WP_ADMIN_EMAIL=admin@example.com

echo Waiting WordPress to start...
timeout /t 10 >nul

echo Installing WP core
docker exec -u 33:33 woo_wpcli wp core install --url="%WP_URL%" --title="%WP_TITLE%" --admin_user="%WP_ADMIN_USER%" --admin_password="%WP_ADMIN_PASS%" --admin_email="%WP_ADMIN_EMAIL%" --skip-email

echo Installing and activating Astra theme
docker exec -u 33:33 woo_wpcli wp theme install astra --activate

echo Installing essential plugins
docker exec -u 33:33 woo_wpcli wp plugin install woocommerce elementor wordpress-seo wp-super-cache wordfence woocommerce-mercadopago woocommerce-correios --activate

echo Creating WooCommerce default pages
docker exec -u 33:33 woo_wpcli wp wc tool run create_pages --user=%WP_ADMIN_USER%

echo Creating Home page and setting as front page
for /f %%i in ('docker exec -u 33:33 woo_wpcli wp post create --post_type=page --post_title^="Home" --post_status^=publish --porcelain') do set HOME_ID=%%i
docker exec -u 33:33 woo_wpcli wp option update show_on_front page
docker exec -u 33:33 woo_wpcli wp option update page_on_front %HOME_ID%

echo Creating sample products
for /f %%i in ('docker exec -u 33:33 woo_wpcli wp post create --post_type=product --post_title^="Camisa Fitness" --post_status^=publish --porcelain') do set PID1=%%i
docker exec -u 33:33 woo_wpcli wp post meta set %PID1% _regular_price 79.90
docker exec -u 33:33 woo_wpcli wp post meta set %PID1% _price 79.90

for /f %%i in ('docker exec -u 33:33 woo_wpcli wp post create --post_type=product --post_title^="Shorts Esportivo" --post_status^=publish --porcelain') do set PID2=%%i
docker exec -u 33:33 woo_wpcli wp post meta set %PID2% _regular_price 59.90
docker exec -u 33:33 woo_wpcli wp post meta set %PID2% _price 59.90

docker exec -u 33:33 woo_wpcli wp term create product_cat "Vestuário"
for /f %%i in ('docker exec -u 33:33 woo_wpcli wp term list product_cat --field^=term_id ^| head -n 1') do set CAT_ID=%%i
docker exec -u 33:33 woo_wpcli wp term relationship add %PID1% product_cat %CAT_ID%
docker exec -u 33:33 woo_wpcli wp term relationship add %PID2% product_cat %CAT_ID%

echo Flushing caches
docker exec -u 33:33 woo_wpcli wp cache flush

echo.
echo ==================================
echo  Site pronto!
echo  URL: %WP_URL%
echo  Admin: %WP_URL%/wp-admin
echo  Usuario: %WP_ADMIN_USER%
echo  Senha: %WP_ADMIN_PASS%
echo ==================================
