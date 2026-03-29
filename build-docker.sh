#!/usr/bin/env bash

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
IMAGE_NAME="${IMAGE_NAME:-bmcu-builder}"
ENV_NAME="${ENV_NAME:-genericCH32V203C8T6}"
OUTPUT_DIR="${OUTPUT_DIR:-$SCRIPT_DIR/build}"

mkdir -p "$OUTPUT_DIR"

docker build -f "$SCRIPT_DIR/Dockerfile.build" -t "$IMAGE_NAME" "$SCRIPT_DIR"

docker run --rm \
  -v "$SCRIPT_DIR:/work" \
  -v bmcu-platformio-cache:/root/.platformio \
  "$IMAGE_NAME" \
  pio run -e "$ENV_NAME"

for artifact in firmware.bin firmware.elf firmware.hex; do
  artifact_path="$SCRIPT_DIR/.pio/build/$ENV_NAME/$artifact"
  if [[ -f "$artifact_path" ]]; then
    cp "$artifact_path" "$OUTPUT_DIR/$artifact"
  fi
done

printf 'Artifacts copied to %s\n' "$OUTPUT_DIR"
