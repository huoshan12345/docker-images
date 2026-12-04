FROM ghcr.io/sagernet/sing-box:latest

RUN apk add --no-cache jq

COPY entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh

EXPOSE 1080/tcp 1080/udp

ENTRYPOINT ["/entrypoint.sh"]
CMD ["sing-box", "run", "-c", "/etc/sing-box/config.json"]
