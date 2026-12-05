FROM eclipse-temurin:21-jre-noble

ARG RIEMANN_VERSION=0.3.12
ENV RIEMANN_VERSION=${RIEMANN_VERSION}

LABEL org.opencontainers.image.title="riemann" \
      org.opencontainers.image.description="Riemann ${RIEMANN_VERSION} event processor" \
      org.opencontainers.image.source="https://github.com/raykrueger/riemann-docker" \
      org.opencontainers.image.licenses="MIT" \
      org.opencontainers.image.authors="Ray Krueger"

RUN apt-get update \
 && apt-get install -y --no-install-recommends bzip2 \
 && rm -rf /var/lib/apt/lists/* \
 && curl -fsSL -O "https://github.com/riemann/riemann/releases/download/${RIEMANN_VERSION}/riemann-${RIEMANN_VERSION}.tar.bz2" \
 && curl -fsSL -O "https://github.com/riemann/riemann/releases/download/${RIEMANN_VERSION}/riemann-${RIEMANN_VERSION}.tar.bz2.md5" \
 && md5sum -c "riemann-${RIEMANN_VERSION}.tar.bz2.md5" \
 && tar xjf "riemann-${RIEMANN_VERSION}.tar.bz2" \
 && cp -r "riemann-${RIEMANN_VERSION}"/* /usr/local/ \
 && rm -rf "riemann-${RIEMANN_VERSION}"* /usr/local/etc/riemann.config \
 && mkdir -p /usr/local/etc/riemann

COPY etc/ /usr/local/etc/riemann/

RUN useradd --system --create-home --home-dir /var/lib/riemann --shell /usr/sbin/nologin riemann \
 && chown -R riemann:riemann /usr/local/etc/riemann /var/lib/riemann

USER riemann
WORKDIR /var/lib/riemann

EXPOSE 5555/tcp 5555/udp 5556/tcp

CMD ["/usr/local/bin/riemann", "/usr/local/etc/riemann/riemann.config"]
