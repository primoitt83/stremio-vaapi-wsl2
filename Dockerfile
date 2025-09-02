# Builder image
FROM ubuntu:jammy as builder-stremio

ENV DEBIAN_FRONTEND=noninteractive

## install dependencies
RUN mkdir -p /srv
WORKDIR /srv
RUN \
    apt update && \
    apt install -y git wget curl && \
    curl -sL https://deb.nodesource.com/setup_20.x | bash - && \
    apt install -y nodejs && \
    npm install -g corepack && \
    corepack enable

ARG BRANCH=development
RUN REPO="https://github.com/Stremio/stremio-web.git"; if [ "$BRANCH" == "release" ];then git clone "$REPO" --depth 1 --branch $(git ls-remote --tags --refs $REPO | awk '{print $2}' | sort -V | tail -n1 | cut -d/ -f3); else git clone --depth 1 --branch "$BRANCH" https://github.com/Stremio/stremio-web.git; fi

WORKDIR /srv/stremio-web

COPY ./load_localStorage.js ./src/load_localStorage.js
RUN sed -i "/entry: {/a \\        loader: './src/load_localStorage.js'," webpack.config.js

RUN yarn install --no-audit --no-optional --mutex network --no-progress --ignore-scripts
RUN yarn build

RUN wget $(wget -O- https://raw.githubusercontent.com/Stremio/stremio-shell/master/server-url.txt) && wget -mkEpnp -nH "https://app.strem.io/" "https://app.strem.io/worker.js" "https://app.strem.io/images/stremio.png" "https://app.strem.io/images/empty.png" -P build/shell/ || true

########################################################################
FROM ubuntu:jammy as release

ARG VERSION=main
RUN mkdir -p /srv/stremio-server
WORKDIR /srv/stremio-server
COPY --from=builder-stremio /srv/stremio-web/build ./build
COPY --from=builder-stremio /srv/stremio-web/server.js ./

ENV DEBIAN_FRONTEND=noninteractive

## add dependencies
RUN \
    apt update && \
    apt install -y \
    wget \
    curl \
    libbluray2 \
    libelf1 \
    libexpat1 \
    libllvm15 \
    libmp3lame0 \
    libopenmpt0 \
    libopus0 \
    libpciaccess0 \
    libtheora0 \
    libvorbis0a \
    libvorbisenc2 \
    libvpx7 \
    libwebp7 \
    libwebpmux3 \
    libx11-xcb1 \
    libx264-163 \
    libx265-199 \
    libxcb-dri2-0 \
    libxcb-dri3-0 \
    libxcb-present0 \
    libxcb-randr0 \
    libxcb-shm0 \
    libxcb-sync1 \
    libxcb-xfixes0 \
    libxcb1 \
    libxshmfence1 \
    libzvbi0 \
    ocl-icd-libopencl1 \
    libopencl-1.1-1 \
    libopencl-1.2-1

## install ffmpeg-vaapi
RUN \
    wget https://repo.jellyfin.org/files/ffmpeg/ubuntu/latest-6.x/amd64/jellyfin-ffmpeg6_6.0.1-8-jammy_amd64.deb && \
    dpkg -i *.deb && \
    mv /usr/lib/jellyfin-ffmpeg/ffmpeg /usr/bin && \
    chmod +x /usr/bin/ffmpeg && \ 
    rm *.deb

## install mesa=23.2.1 from jammy repo
RUN \
    apt install -y vainfo mesa-va-drivers=23.2.1-1ubuntu3.1~22.04.3 && \
    apt install -y mesa-vulkan-drivers=23.2.1-1ubuntu3.1~22.04.3 && \
    apt install -y vulkan-tools=1.3.204.0+dfsg1-1

ADD get-videos.sh /opt
RUN \
    chmod +x /opt/get-videos.sh

## Add nginx and nodejs
RUN \
    curl -sL https://deb.nodesource.com/setup_20.x | bash - && \
    apt install -y nodejs && \
    apt install -y nginx apache2-utils && \
    useradd -r -s /sbin/nologin nginx

## Copy files    
COPY ./nginx/ /etc/nginx/
COPY ./stremio-web-service-run.sh ./
COPY ./certificate.js ./
RUN chmod +x stremio-web-service-run.sh
COPY ./restart_if_idle.sh ./
RUN chmod +x restart_if_idle.sh
COPY localStorage.json ./

## lot of env
ENV FFMPEG_BIN=
ENV FFPROBE_BIN=
# default https://app.strem.io/shell-v4.4/
ENV WEBUI_LOCATION=
ENV WEBUI_INTERNAL_PORT=
ENV OPEN=
ENV HLS_DEBUG=
ENV DEBUG=
ENV DEBUG_MIME=
ENV DEBUG_FD=
ENV FFMPEG_DEBUG=
ENV FFSPLIT_DEBUG=
ENV NODE_DEBUG=
ENV NODE_ENV=production
ENV HTTPS_CERT_ENDPOINT=
ENV DISABLE_CACHING=
# disable or enable
ENV READABLE_STREAM=

# Custom application path for storing server settings, certificates, etc
# You can change this but server.js always saves cache to /root/.stremio-server/
ENV APP_PATH=
ENV NO_CORS=
ENV CASTING_DISABLED=

# Do not change the above ENVs. 

# Set this to your lan or public ip.
ENV IPADDRESS=
# Set this to your domain name
ENV DOMAIN=
# Set this to the path to your certificate file
ENV CERT_FILE=

# Server url
ENV SERVER_URL=
ENV AUTO_SERVER_URL=0

# Basic Auth username/password
ENV USERNAME=
ENV PASSWORD=

## cleanup
RUN \
    apt-get clean autoclean && \
    apt-get autoremove --yes && \
    rm -rf /var/lib/apt/* /tmp/* /var/tmp/* /usr/share/doc/*

VOLUME ["/root/.stremio-server"]

# Expose default ports
EXPOSE 8080
ENTRYPOINT []
CMD ["./stremio-web-service-run.sh"]