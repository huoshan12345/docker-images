#!/usr/bin/env bash
set -euo pipefail

# shellcheck source=build.env
source "${IMAGE_DIR}/build.env"

git clone --depth 1 https://github.com/nezhahq/nezha.git "${WORK_DIR}"

mkdir -p "${WORK_DIR}/dist"
curl -fsSL -o "${WORK_DIR}/dashboard.zip" \
  "https://github.com/nezhahq/nezha/releases/download/v${VERSION}/dashboard-linux-amd64.zip"
unzip -o "${WORK_DIR}/dashboard.zip" -d "${WORK_DIR}/dist"
rm -f "${WORK_DIR}/dashboard.zip"
chmod +x "${WORK_DIR}"/dist/dashboard-*

{
  echo "context=${WORK_DIR}"
  echo "tags<<EOF"
  echo "${DOCKERHUB_USERNAME}/${IMAGE_NAME}:latest"
  echo "${DOCKERHUB_USERNAME}/${IMAGE_NAME}:${VERSION}"
  echo "EOF"
} >> "${GITHUB_OUTPUT}"
