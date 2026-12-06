# Purpose: Runs the gcodeguard stdio MCP server from the checksummed static Linux release binary (x86_64 or arm64).
# Key API: docker build -t gcodeguard . && docker run -i --rm -v "$PWD:/work:ro" gcodeguard   (then pass paths under /work)
# Core Invariant: The image holds one static binary and nothing else; it runs as an unprivileged user and needs no network.
FROM alpine:3.22 AS fetch

ARG GCODEGUARD_VERSION=0.1.0
ARG SHA256_LINUX_X86_64=93df915b74882bc93e1e63484f071685d58209b144db4b6e8cd0150496f0bc30
ARG SHA256_LINUX_ARM64=37c1d9a61601072651dedbdd588c1f20712b6808fe3163e2fe69567295631986

RUN set -eu; \
    case "$(uname -m)" in \
      x86_64) arch=x86_64; sum="$SHA256_LINUX_X86_64" ;; \
      aarch64) arch=arm64; sum="$SHA256_LINUX_ARM64" ;; \
      *) echo "unsupported architecture: $(uname -m)" >&2; exit 1 ;; \
    esac; \
    name="gcodeguard-${GCODEGUARD_VERSION}-linux-${arch}"; \
    wget -q -O /tmp/gcodeguard.tar.gz "https://github.com/raydeoliveira/gcodeguard/releases/download/v${GCODEGUARD_VERSION}/${name}.tar.gz"; \
    echo "${sum}  /tmp/gcodeguard.tar.gz" | sha256sum -c -; \
    tar -xzf /tmp/gcodeguard.tar.gz -C /tmp; \
    install -m 0755 "/tmp/${name}/gcodeguard" /gcodeguard

FROM scratch
COPY --from=fetch /gcodeguard /usr/local/bin/gcodeguard
USER 65534:65534
ENTRYPOINT ["/usr/local/bin/gcodeguard", "mcp"]
