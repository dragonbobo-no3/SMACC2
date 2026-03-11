#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT_DIR"

find smacc2_sm_reference_library -mindepth 1 -maxdepth 1 -type d -exec sh -c 'rm -f "$1/COLCON_IGNORE"' _ {} \;
rm -f smacc2_performance_tools/COLCON_IGNORE
rm -f smacc2_dev_tools/COLCON_IGNORE
find smacc2_client_library -mindepth 1 -maxdepth 1 -type d -exec sh -c 'rm -f "$1/COLCON_IGNORE"' _ {} \;

echo "Minimal mode disabled."
echo "All packages re-enabled for colcon discovery."
