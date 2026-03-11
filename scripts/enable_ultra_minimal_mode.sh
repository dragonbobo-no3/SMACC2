#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT_DIR"

echo "Enabling ultra-minimal mode (framework-only)..."

# 忽略所有示例状态机（包括my_robot_arm_sm，因为它在独立工作空间）
find smacc2_sm_reference_library -mindepth 1 -maxdepth 1 -type d -exec sh -c 'touch "$1/COLCON_IGNORE"' _ {} \;

# 忽略性能工具和开发工具
touch smacc2_performance_tools/COLCON_IGNORE
touch smacc2_dev_tools/COLCON_IGNORE

# 忽略event generators（如果不使用）
for d in smacc2_event_generator_library/*/; do
	touch "$d/COLCON_IGNORE"
done

# 保留state reactors（sr_all_events_go, sr_conditional, sr_event_countdown）
for d in smacc2_state_reactor_library/*/; do
	rm -f "$d/COLCON_IGNORE"
done

# 客户端库：全部忽略（已迁移到应用工作空间）
for d in smacc2_client_library/*/; do
	touch "$d/COLCON_IGNORE"
done

echo ""
echo "Ultra-minimal mode enabled."
echo "Active packages:"
echo "  - smacc2 (core framework)"
echo "  - smacc2_msgs (messages)"
echo "  - sr_all_events_go (state reactor)"
echo "  - sr_conditional (state reactor)"
echo "  - sr_event_countdown (state reactor)"
echo ""
echo "Total: ~5 packages"
echo ""
echo "Note: my_robot_arm_sm is now in /home/agx/my_robot_arm_ws"
