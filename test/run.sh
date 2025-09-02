#!/bin/bash
set -e

# Ir para a pasta de trabalho (opcional)
cd /opt

# 1. Baixa a URL definida em server-url.txt e salva o conteúdo
SERVER_URL=$(wget -qO- https://raw.githubusercontent.com/Stremio/stremio-shell/master/server-url.txt)
echo "Servidor encontrado: $SERVER_URL"

# Baixa o recurso da URL (se falhar, continua sem erro)
wget "$SERVER_URL" -O server.conf || true

# 2. Baixa os arquivos do app.strem.io e salva em build/shell/
mkdir -p build/shell
wget -mkEpnp -nH \
    "https://app.strem.io/" \
    "https://app.strem.io/worker.js" \
    "https://app.strem.io/images/stremio.png" \
    "https://app.strem.io/images/empty.png" \
    -P build/shell/ || true