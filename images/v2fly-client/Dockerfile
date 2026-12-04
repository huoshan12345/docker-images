FROM v2fly/v2fly-core

RUN apk add --no-cache jq

COPY config.json /etc/v2fly/

COPY entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh

ENTRYPOINT ["/entrypoint.sh"]

CMD ["/usr/bin/v2ray", "-c", "/etc/v2fly/config.json"]
