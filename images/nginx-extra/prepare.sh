#!/usr/bin/env bash
set -euo pipefail

# shellcheck source=build.env
source "${IMAGE_DIR}/build.env"

mkdir -p "${WORK_DIR}"
curl -fsSL -o "${WORK_DIR}/Dockerfile" \
  https://raw.githubusercontent.com/nginx/docker-nginx/master/modules/Dockerfile

{
  echo "context=${WORK_DIR}"
  echo "tags<<EOF"
  echo "${DOCKERHUB_USERNAME}/${IMAGE_NAME}:latest"
  echo "${DOCKERHUB_USERNAME}/${IMAGE_NAME}:${NGINX_VERSION}"
  echo "EOF"
  echo "build_args<<EOF"
  echo "NGINX_VERSION=${NGINX_VERSION}"
  echo "PKG_RELEASE=${PKG_RELEASE}"
  echo "ENABLED_MODULES=${ENABLED_MODULES}"
  echo "EOF"
} >> "${GITHUB_OUTPUT}"
