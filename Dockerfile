FROM alpine:3.23
ARG TARGETPLATFORM
RUN adduser -D -H -u 10001 template
COPY $TARGETPLATFORM/template /usr/bin/template
USER 10001
ENTRYPOINT ["/usr/bin/template"]
