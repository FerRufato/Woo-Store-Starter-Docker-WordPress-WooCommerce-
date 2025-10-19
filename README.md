# Woo Store Starter (Docker + WordPress + WooCommerce)

Projeto pronto para levantar uma loja WooCommerce localmente, com tema Astra e plugins essenciais.

## Requisitos
- Docker Desktop 4+
- 2 GB de RAM livres
- Porta 8080 disponível no seu computador

## Como subir
1) Abra um terminal na pasta do projeto e rode:
```
docker compose up -d
```

2) Aguarde ~10s e execute o script de setup:

- **Windows**:
```
setup.bat
```

- **macOS/Linux**:
```
chmod +x setup.sh
./setup.sh
```

Isso irá:
- Instalar o WordPress automaticamente
- Ativar o tema Astra
- Instalar e ativar plugins: WooCommerce, Elementor, Yoast SEO, WP Super Cache, Wordfence, Mercado Pago, Correios
- Criar páginas padrão do WooCommerce
- Criar página **Home** e defini-la como inicial
- Criar 2 produtos de exemplo

## URLs
- Site: http://localhost:8080
- Admin: http://localhost:8080/wp-admin
  - Usuário: `admin`
  - Senha: `admin123`

## Notas
- Para pagamentos reais, gere chaves **LIVE** no gateway (ex.: Mercado Pago) e configure em **WooCommerce > Configurações > Pagamentos**.
- Para frete, use **Correios** (configurar CEP de origem) ou instale o plugin do **Melhor Envio** manualmente, se preferir.
- Para alterar o título/usuário/senha antes de rodar `setup`, defina variáveis de ambiente:
  - macOS/Linux:
    ```bash
    WP_URL=http://localhost:8080 WP_TITLE="Minha Loja" WP_ADMIN_USER=fernanda WP_ADMIN_PASS=senhaSegura ./setup.sh
    ```
  - Windows (PowerShell):
    ```powershell
    $env:WP_URL="http://localhost:8080"; $env:WP_TITLE="Minha Loja"; $env:WP_ADMIN_USER="fernanda"; $env:WP_ADMIN_PASS="senhaSegura"; ./setup.bat
    ```

## Encerrar/limpar
- Parar:
```
docker compose down
```
- Parar e remover volumes do banco (reset total):
```
docker compose down -v
```

Bom trabalho! 🎉
