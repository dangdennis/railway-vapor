FROM swift:6.4.4-noble AS build
WORKDIR /build
RUN apt-get update && apt-get install -y --no-install-recommends libjemalloc-dev \
    && rm -rf /var/lib/apt/lists/*

COPY Package.swift Package.resolved ./
RUN swift package --only-use-versions-from-resolved-file resolve

COPY Sources Sources
COPY Tests Tests
RUN swift build -c release --product App --only-use-versions-from-resolved-file \
        --static-swift-stdlib -Xlinker -ljemalloc \
    && bin="$(swift build -c release --show-bin-path)" \
    && mkdir /staging \
    && cp "$bin/App" /usr/libexec/swift/linux/swift-backtrace-static /staging/ \
    && find "$bin" -maxdepth 1 -name '*.resources' -exec cp -R {} /staging/ \;

FROM ubuntu:noble
RUN apt-get update && apt-get install -y --no-install-recommends ca-certificates libjemalloc2 tzdata \
    && rm -rf /var/lib/apt/lists/* \
    && useradd --system --user-group --home-dir /app vapor
WORKDIR /app
COPY --from=build /staging/ ./
COPY Public ./Public
COPY Resources ./Resources

ENV SWIFT_BACKTRACE=enable=yes,sanitize=yes,threads=all,images=all,interactive=no,swift-backtrace=./swift-backtrace-static
USER vapor
EXPOSE 8080
ENTRYPOINT ["./App"]
CMD ["serve", "--env", "production", "--hostname", "0.0.0.0"]
