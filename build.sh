#!/usr/bin/env bash
set -euo pipefail

IMAGE_NAME="ubi8-py2"
IMAGE_TAG="1.3"
TAR_NAME="${IMAGE_NAME}_${IMAGE_TAG}.tar"

echo "Building image ${IMAGE_NAME}:${IMAGE_TAG}..."
docker build -t "${IMAGE_NAME}:${IMAGE_TAG}" .

echo "Saving image to ${TAR_NAME}..."
docker save -o "${TAR_NAME}" "${IMAGE_NAME}:${IMAGE_TAG}"

echo "Done."
echo "Tarball created: ${TAR_NAME}"
