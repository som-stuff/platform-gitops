#!/usr/bin/env bash
set -euo pipefail

# Usage: update-image-tag.sh <project> <environment> <image-tag>
# Updates image.tag in projects/<project>/chart/values-<environment>.yaml
PROJECT="${1:?project required}"
ENVIRONMENT="${2:?environment required}"
IMAGE_TAG="${3:?image tag required}"
ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
VALUES_FILE="${ROOT_DIR}/projects/${PROJECT}/chart/values-${ENVIRONMENT}.yaml"

if [[ ! -f "${VALUES_FILE}" ]]; then
  echo "values file not found: ${VALUES_FILE}" >&2
  exit 1
fi

if ! command -v yq >/dev/null 2>&1; then
  echo "yq (v4) is required but was not found in PATH" >&2
  exit 1
fi

yq -i ".image.tag = \"${IMAGE_TAG}\"" "${VALUES_FILE}"
echo "Updated ${VALUES_FILE}: image.tag=${IMAGE_TAG}"
