FROM golang:1.24-bookworm AS build
WORKDIR /src
RUN apt-get update && apt-get install -y --no-install-recommends make \
    && rm -rf /var/lib/apt/lists/*
COPY . .
RUN make test build \
    && CGO_ENABLED=0 go build -trimpath -ldflags="-s -w" -o /evergreen-serve ./cmd/serve

FROM scratch
COPY --from=build /evergreen-serve /evergreen-serve
COPY --from=build /src/dist /site
USER 65532:65532
EXPOSE 8080
ENTRYPOINT ["/evergreen-serve", "-dir", "/site", "-addr", "0.0.0.0:8080"]
