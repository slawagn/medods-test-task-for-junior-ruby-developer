FROM ruby:3.4.8-alpine3.23

RUN apk update && \
      apk add \
      bash \
      build-base \
      yaml-dev

WORKDIR /workspace
