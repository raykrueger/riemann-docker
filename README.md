# riemann-docker

Riemann in a container — real-time event processing and alerting with a single
`docker run`, no JVM setup required.

[Riemann](https://riemann.io) watches streams of events from your systems and
services, indexing, aggregating, and alerting on them as they arrive. Assembling
that by hand means tracking down a JVM, the release tarball, and the right
config layout. This repo packages the official Riemann 0.3.12 release on an
Eclipse Temurin 21 JRE base: the tarball is checksum-verified at build time,
the process runs as a non-root user, and configuration is a single mounted
file.

## Requirements

- Docker

## Installation

Pull the published image:

    docker pull raykrueger/riemann

or build from source, which always gets you the version pinned in this repo:

    git clone https://github.com/raykrueger/riemann-docker.git
    cd riemann-docker
    make build

To build a different Riemann release:

    docker build --build-arg RIEMANN_VERSION=0.3.13 -t raykrueger/riemann .

## Quick start

    docker run --rm -it -p 5555:5555 -p 5556:5556 raykrueger/riemann

After a few seconds the log shows the servers coming online:

    INFO ... riemann.transport.tcp - TCP server 0.0.0.0 5555 online
    INFO ... riemann.transport.udp - UDP server 0.0.0.0 5555 16384 -1 online
    INFO ... riemann.transport.websockets - Websockets server 0.0.0.0 5556 online
    INFO ... riemann.core - Hyperspace core online

Point event producers (riemann clients, collectd, your own scripts) at port
5555 — events are indexed and echoed to the log. That's Riemann working.

## Ports

| Port | Protocol  | Use                                        |
|------|-----------|--------------------------------------------|
| 5555 | TCP, UDP  | Event ingestion                            |
| 5556 | TCP       | Websockets (e.g. riemann-dash)             |

Unless you're running the Riemann web application you can leave 5556 unmapped.

## Configuration

The default config starts the servers on `0.0.0.0`, logs every inbound event
to the console, and indexes them with a 60 second TTL.

Replace it by mounting your own file over
`/usr/local/etc/riemann/riemann.config`:

    docker run --rm -it -p 5555:5555 \
      -v /path/to/riemann.config:/usr/local/etc/riemann/riemann.config \
      raykrueger/riemann

Or start your own image from this one:

    FROM raykrueger/riemann
    COPY riemann.config /usr/local/etc/riemann/riemann.config

Streams, alerting, and forwarding all live in that file. See the
[Riemann quickstart](https://riemann.io/quickstart.html) and
[documentation](https://riemann.io/howto.html) for what it can do.

The container runs as the non-root `riemann` user; a mounted config just needs
to be readable by it.

## Make targets

| Target        | Effect                                       |
|---------------|----------------------------------------------|
| `make build`  | Build the image as `raykrueger/riemann`      |
| `make run`    | Build, then run with 5555/5556 mapped        |
| `make shell`  | Bash inside the image                        |

## Contributing

Issues and pull requests are welcome at
[raykrueger/riemann-docker](https://github.com/raykrueger/riemann-docker).
To test changes locally, `make build` then `make run`, and confirm all three
servers come online in the log.

## License

MIT — see [LICENSE](LICENSE). The bundled Riemann distribution is licensed by
its authors under the
[Eclipse Public License 1.0](https://github.com/riemann/riemann/blob/master/LICENSE).
