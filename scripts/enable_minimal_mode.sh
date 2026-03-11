#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT_DIR"

find smacc2_sm_reference_library -mindepth 1 -maxdepth 1 -type d ! -name my_robot_arm_sm -exec sh -c 'touch "$1/COLCON_IGNORE"' _ {} \;
touch smacc2_performance_tools/COLCON_IGNORE
touch smacc2_dev_tools/COLCON_IGNORE

for d in smacc2_client_library/*/; do
	touch "$d/COLCON_IGNORE"
done

echo "Minimal mode enabled."
echo "Kept active: smacc2 core + my_robot_arm_sm (all cl_* ignored in SMACC2)"
