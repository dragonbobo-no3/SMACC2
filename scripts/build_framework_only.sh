#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT_DIR"

echo "Building SMACC2 in ultra-minimal mode (framework only)..."
echo ""

# 启用ultra-minimal模式
"$ROOT_DIR/scripts/enable_ultra_minimal_mode.sh"

echo ""
echo "Starting build..."
cd /home/agx/ros2_ws

# 清理旧的构建（可选）
# rm -rf build/ install/

# 构建（只编译框架核心，不包含应用侧 my_robot_arm_cl）
colcon build --symlink-install --packages-select smacc2 smacc2_msgs sr_all_events_go sr_conditional sr_event_countdown

echo ""
echo "Build complete!"
echo "This workspace now contains only the SMACC2 framework."
echo "Use /home/agx/my_robot_arm_ws for application development."
