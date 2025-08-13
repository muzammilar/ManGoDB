# The GO_VERSION arg is passed from outside
ARG GO_VERSION

# Stage 1: Builder
FROM golang:${GO_VERSION}-alpine AS builder

# Install make
RUN apk add --no-cache make

WORKDIR /mango

# Copy the Go modules files and download dependencies
COPY go.mod go.sum Makefile ./
RUN make modtidy

# Copy the rest of the application source code
COPY . .
RUN pwd
RUN ls -al

# Build the webserver and the client
RUN make

# Stage 2: Webserver
FROM alpine:latest AS webserver

WORKDIR /app

# Copy the webserver binary from the builder stage
COPY --from=builder /mango/build/mangoserver /usr/local/bin/mangoserver

# Expose the port the webserver listens on
EXPOSE 8080

# Command to run the webserver
CMD ["mangoserver"]

# Stage 3: Client
FROM alpine:latest AS client

WORKDIR /app

# Copy the client binary from the builder stage
COPY --from=builder /mango/build/mangocli /usr/local/bin/mangocli
