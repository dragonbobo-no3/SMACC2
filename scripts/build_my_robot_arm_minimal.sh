#!/usr/bin/env bash
set -euo pipefail

WS_DIR="${1:-$HOME/ros2_ws}"

source /opt/ros/humble/setup.bash
cd "$WS_DIR"

colcon build --packages-up-to my_robot_arm_sm --symlink-install

echo "Build done: packages up to my_robot_arm_sm"
