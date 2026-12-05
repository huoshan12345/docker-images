FROM ghcr.io/xtls/xray-core:latest AS xray

FROM alpine:latest

RUN apk add --no-cache ca-certificates jq tzdata

COPY --from=xray /usr/local/bin/xray /usr/local/bin/xray
COPY --from=xray /usr/local/share/xray/ /usr/local/share/xray/
COPY entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh

EXPOSE 1080/tcp 1080/udp

ENTRYPOINT ["/entrypoint.sh"]
CMD ["xray", "run", "-c", "/etc/xray/config.json"]
