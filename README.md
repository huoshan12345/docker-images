# docker-images

Unified repository for building and pushing custom Docker images to Docker Hub (`huoshan12345/*`).

## Images

| Directory | Image | Tags | Notes |
| :--- | :--- | :--- | :--- |
| `images/v2fly-client` | `huoshan12345/v2fly-client` | `:latest` | Custom v2fly client with env-based entrypoint |
| `images/nginx-extra` | `huoshan12345/nginx-extra` | `:latest`, `:<NGINX_VERSION>` | Official nginx modules Dockerfile with extra modules (`ndk`, `lua`, `subs-filter`) |
| `images/nezha` | `huoshan12345/nezha` | `:latest`, `:<VERSION>` | Nezha dashboard built from upstream `nezhahq/nezha` |

## Adding a New Image

1. Create `images/<name>/` containing a `Dockerfile` (or `build.env` + `prepare.sh` for upstream builds / custom tags / build args).
2. Add `<name>` to `env.IMAGES` in `.github/workflows/build.yml`.

## Building

- Pushing to `main` builds only the image directories modified in the push (changes to `docker-compose*.yml` do not trigger image builds). Pushing changes to `.github/workflows/build.yml` builds all images.
- Manual runs (`workflow_dispatch`) accept a `target` string: `all` (default) or comma-separated image names (for example `nezha,nginx-extra`).

## Secrets (SOPS)

Sensitive Docker Compose overrides are stored as SOPS-encrypted `*.encrypted.yml` files using age keys defined in `build/.sops.yaml`. Decrypted `*.decrypted.yml` files are gitignored.

- Decrypt locally: `./build/decrypt.ps1`
- Encrypt changes: `./build/encrypt.ps1`
- Run `v2fly-client` locally after decrypting: `docker compose -f images/v2fly-client/docker-compose.yml -f images/v2fly-client/docker-compose.decrypted.yml up -d`
