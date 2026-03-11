#!/usr/bin/env bash
set -euo pipefail

SMACC2_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SRC_PKG_DIR="$SMACC2_DIR/smacc2_sm_reference_library/my_robot_arm_sm"

TARGET_WS="${1:-$HOME/my_robot_arm_ws}"
TARGET_SRC_DIR="$TARGET_WS/src"
TARGET_PKG_DIR="$TARGET_SRC_DIR/my_robot_arm_sm"

if [[ ! -d "$SRC_PKG_DIR" ]]; then
  echo "Source package not found: $SRC_PKG_DIR"
  exit 1
fi

mkdir -p "$TARGET_SRC_DIR"

if [[ -e "$TARGET_PKG_DIR" ]]; then
  echo "Target already exists: $TARGET_PKG_DIR"
  echo "Please remove or rename it, then retry."
  exit 1
fi

cp -a "$SRC_PKG_DIR" "$TARGET_PKG_DIR"

cat <<EOF
Export complete.

Source:
  $SRC_PKG_DIR
Target:
  $TARGET_PKG_DIR

Next steps:
1) Build dependency workspace (SMACC2 core/clients) once.
2) Build app workspace:
   source /opt/ros/humble/setup.bash
   source <dependency_ws>/install/setup.bash
   cd $TARGET_WS
   colcon build --symlink-install

Optional:
- Initialize git repo for the extracted package:
   cd $TARGET_PKG_DIR
   git init
EOF
