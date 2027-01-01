# Image server NelayanKU. Konfigurasi diberikan saat dijalankan (SRD 11.2).
# Versi Go disamakan dengan go.mod.
FROM golang:1.27.5-alpine AS bangun
WORKDIR /src
COPY go.mod go.sum ./
RUN go mod download
COPY . .
RUN --mount=type=cache,target=/root/.cache/go-build \
    CGO_ENABLED=0 go build -trimpath -o /nelayanku ./cmd/nelayanku

FROM alpine:3.25
# Data zona waktu untuk Asia/Jakarta.
RUN apk add --no-cache tzdata
COPY --from=bangun /nelayanku /usr/local/bin/nelayanku
USER 10001:10001
EXPOSE 8080
ENTRYPOINT ["nelayanku"]
CMD ["serve"]
