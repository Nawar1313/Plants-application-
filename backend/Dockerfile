# syntax=docker/dockerfile:1

FROM golang:1.23-alpine AS base
WORKDIR /app
RUN apk add --no-cache git

FROM base AS deps
COPY go.mod go.sum ./
RUN go mod download

FROM deps AS dev
COPY . .
RUN go build -o /app/api ./cmd/api && go build -o /app/worker ./cmd/worker
ENTRYPOINT ["/app/api"]

FROM deps AS build
COPY . .
RUN CGO_ENABLED=0 GOOS=linux go build -ldflags="-s -w" -o /app/api ./cmd/api
RUN CGO_ENABLED=0 GOOS=linux go build -ldflags="-s -w" -o /app/worker ./cmd/worker

FROM scratch AS api
COPY --from=build /etc/ssl/certs/ca-certificates.crt /etc/ssl/certs/
COPY --from=build /app/api /api
ENTRYPOINT ["/api"]

FROM scratch AS worker
COPY --from=build /etc/ssl/certs/ca-certificates.crt /etc/ssl/certs/
COPY --from=build /app/worker /worker
ENTRYPOINT ["/worker"]
