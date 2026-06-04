ARG BASE_IMAGE=ghcr.io/ublue-os/bazzite-dx-nvidia:stable

# Stage 2: Final Image
FROM scratch AS ctx
COPY build_files /

FROM ${BASE_IMAGE}

ARG IMAGE_NAME="${IMAGE_NAME:-ublue-nix}"
ARG IMAGE_VENDOR="${IMAGE_VENDOR:-aelxna}"

## Base image uses bazzite-dx variants for developer features
## This includes development tools, containers setup, and optional nvidia drivers

### INSTALL CLI TOOLS AND SETUP
RUN --mount=type=bind,from=ctx,source=/,target=/ctx \
    --mount=type=cache,dst=/var/cache \
    --mount=type=cache,dst=/var/log \
    --mount=type=tmpfs,dst=/tmp \
    /ctx/build.sh

### COPY CONFIG FILES FOR NEW USERS
COPY --from=ctx /config/bash-config.sh /etc/skel/.bashrc
COPY --from=ctx /config/zsh-config.sh /etc/skel/.zshrc
COPY --from=ctx /config/fish-config.fish /etc/skel/.config/fish/config.fish
COPY --from=ctx /config/.ghostty-cache.sh /etc/skel/.ghostty-cache.sh

### CREATE NIX DIRECTORY
# Optional: for users who want to install nix later
RUN mkdir -p /nix

### LINTING
RUN bootc container lint
