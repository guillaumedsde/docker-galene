FROM golang:1-alpine AS build

USER 1000
WORKDIR /galene

ARG GALENE_COMMIT
ADD https://github.com/jech/galene.git#${GALENE_COMMIT} /galene
ARG CGO_ENABLED=0
ARG GOCACHE=/gocache

RUN --mount=type=cache,uid=1000,gid=1000,target=/gocache \
    go build -trimpath -ldflags='-s -w'

FROM scratch

COPY --from=build --chmod=0555 --chown=0:0 /galene/galene /galene
COPY --from=build --chmod=0555 --chown=0:0 /galene/static /static

USER 1000

EXPOSE 8443

ENTRYPOINT ["/galene"]
CMD ["-static", "/static"]
