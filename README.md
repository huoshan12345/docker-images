# docker-images

Unified repository for building and pushing custom Docker images to Docker Hub (`huoshan12345/*`).

## Images

| Directory | Image | Tags | Notes |
| :--- | :--- | :--- | :--- |
| `images/v2fly-client` | `huoshan12345/v2fly-client` | `:latest` | Custom v2fly client with env-based entrypoint |
| `images/sing-box-client` | `huoshan12345/sing-box-client` | `:latest` | Custom sing-box SOCKS5 client supporting Shadowsocks, AnyTLS, and VLESS REALITY via env vars |
| `images/xray-client` | `huoshan12345/xray-client` | `:latest` | Custom Xray-core SOCKS5 client supporting VLESS REALITY, VLESS XHTTP REALITY, and Shadowsocks via env vars |
| `images/nginx-extra` | `huoshan12345/nginx-extra` | `:latest`, `:<NGINX_VERSION>` | Official nginx modules Dockerfile with extra modules (`ndk`, `lua`, `subs-filter`) |
| `images/nezha` | `huoshan12345/nezha` | `:latest`, `:<VERSION>` | Nezha dashboard built from upstream `nezhahq/nezha` |

## Adding a New Image

1. Create `images/<name>/` containing a `Dockerfile` (or `build.env` + `prepare.sh` for upstream builds / custom tags / build args).
2. Add `<name>` to `env.IMAGES` in `.github/workflows/build.yml`.

## Building

- Pushing to `main` builds only the image directories modified in the push (changes to `docker-compose*.yml` do not trigger image builds). Pushing changes to `.github/workflows/build.yml` builds all images.
- Manual runs (`workflow_dispatch`) accept a `target` string: `all` (default) or comma-separated image names (for example `nezha,nginx-extra`).
