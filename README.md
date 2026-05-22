# ☕ Grão — Seu diário de cafés especiais

App de avaliação de cafés especiais de Minas Gerais, inspirado no Vivino.  
Permite buscar cafés, avaliar com pontuação SCA (0–100) e manter um histórico pessoal.

---

## Deploy no NAS (via Cloudflare Tunnel)

Você só precisa de dois arquivos no NAS:

### 1. `docker-compose.yml`

```yaml
services:
  grao:
    image: ghcr.io/rapha-carvalho/grao-coffee:latest
    container_name: grao-app
    restart: unless-stopped
    ports:
      - "8080:80"
    networks:
      - grao-net

  cloudflared:
    image: cloudflare/cloudflared:latest
    container_name: grao-tunnel
    restart: unless-stopped
    command: tunnel --no-autoupdate run
    environment:
      - TUNNEL_TOKEN=${CLOUDFLARE_TUNNEL_TOKEN}
    depends_on:
      - grao
    networks:
      - grao-net

networks:
  grao-net:
    driver: bridge
```

### 2. `.env`

```env
CLOUDFLARE_TUNNEL_TOKEN=cole-seu-token-aqui
```

### 3. Subir

```bash
docker compose up -d
```

Para atualizar quando houver nova versão:

```bash
docker compose pull && docker compose up -d
```

---

## Cloudflare Tunnel — configuração

1. Acesse [one.dash.cloudflare.com](https://one.dash.cloudflare.com) → **Networks → Tunnels → Create a tunnel**
2. Escolha **Cloudflared**, dê um nome (ex: `grao-nas`)
3. Copie o **Token** exibido na tela
4. Em **Public Hostname**, configure:
   - Domínio: `cafe.seudominio.com`
   - Service: `http://grao:80`
5. Cole o token no `.env`

---

## Acesso local

Disponível também em `http://ip-do-nas:8080` sem precisar do tunnel.

---

## CI/CD

A cada `git push` na branch `main`, o GitHub Actions:
1. Faz build da imagem Docker
2. Publica em `ghcr.io/rapha-carvalho/grao-coffee:latest`

A imagem fica pública — o NAS não precisa autenticar para fazer `docker pull`.
