# Builds fnm, the Node LTS and pnpm. The final stage adds files under /opt and
# /usr/local/bin, plus libatomic (which Node needs on ARM64).
# PostgreSQL is installed with apt when the sandbox is created: see node-pg-mixin.yaml.
FROM debian:trixie-slim AS build
ARG TARGETARCH
RUN apt-get update \
 && apt-get install -y --no-install-recommends curl ca-certificates unzip libatomic1 \
 && rm -rf /var/lib/apt/lists/*

# Node's ARM64 build needs libatomic, which the agent's image may not have,
# so stage it for the final image.
RUN mkdir -p /out \
 && dpkg -L libatomic1 | grep '/libatomic\.so' | xargs -I{} cp -a --parents {} /out

# fnm
RUN case "$TARGETARCH" in \
      amd64) asset=fnm-linux.zip ;; \
      arm64) asset=fnm-arm64.zip ;; \
      *) echo "unsupported TARGETARCH: $TARGETARCH" >&2; exit 1 ;; \
    esac \
 && curl -fsSL "https://github.com/Schniz/fnm/releases/latest/download/${asset}" -o /tmp/fnm.zip \
 && unzip -q /tmp/fnm.zip -d /usr/local/bin \
 && chmod 0755 /usr/local/bin/fnm

# Node LTS + pnpm
ENV FNM_DIR=/opt/fnm
RUN fnm install --lts \
 && fnm default lts-latest \
 && eval "$(fnm env --shell bash)" \
 && npm install -g pnpm \
 && node --version && pnpm --version

# What the sandbox gets.
FROM scratch
COPY --from=build /out/ /
COPY --from=build /usr/local/bin/fnm /usr/local/bin/fnm
COPY --from=build --chown=1000:1000 /opt/fnm /opt/fnm
ENV FNM_DIR=/opt/fnm \
    PNPM_HOME=/home/agent/.local/share/pnpm \
    PGHOST=/tmp \
    PGUSER=agent \
    PGDATABASE=agent
# sbx appends these to the agent's PATH. /opt/postgresql is created when the
# sandbox installs PostgreSQL (see node-pg-mixin.yaml).
ENV PATH=/opt/fnm/aliases/default/bin:/opt/postgresql/bin:/home/agent/.local/share/pnpm
