FROM debian:12-slim

ARG TML_VERSION=latest
ARG TML_UID=1000
ARG TML_GID=1000

ENV DEBIAN_FRONTEND=noninteractive \
    HOME=/data \
    XDG_DATA_HOME=/data \
    DOTNET_CLI_TELEMETRY_OPTOUT=1

RUN apt-get update \
 && apt-get install -y --no-install-recommends \
      ca-certificates curl wget unzip jq file libicu72 \
 && rm -rf /var/lib/apt/lists/*

RUN set -eux; \
    if [ "$TML_VERSION" = latest ]; then api=releases/latest; else api=releases/tags/$TML_VERSION; fi; \
    url=$(curl -fsSL "https://api.github.com/repos/tModLoader/tModLoader/$api" \
          | jq -r '.assets[] | select(.name=="tModLoader.zip") | .browser_download_url'); \
    test -n "$url"; echo ">>> tModLoader: $url"; \
    mkdir -p /opt/tml; \
    curl -fsSL -o /tmp/tml.zip "$url"; \
    unzip -q /tmp/tml.zip -d /opt/tml; rm /tmp/tml.zip; \
    test -f /opt/tml/start-tModLoaderServer.sh; \
    chmod +x /opt/tml/*.sh

RUN groupadd -g ${TML_GID} tml && useradd -u ${TML_UID} -g ${TML_GID} -d /data tml \
 && mkdir -p /data && chown -R tml:tml /data /opt/tml

COPY --chmod=755 entrypoint.sh /entrypoint.sh
USER tml
WORKDIR /opt/tml
ENTRYPOINT ["/entrypoint.sh"]
