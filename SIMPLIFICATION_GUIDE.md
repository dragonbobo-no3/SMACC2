# SMACC2 Workspace Simplification Guide

## 当前状态分析

### 现有包数量：13个
```bash
cl_keyboard              # ✓ 需要
cl_moveit2z              # ✓ 需要
cl_ros2_timer            # ✓ 需要
common                   # 外部依赖
eg_conditional_generator # ✗ 可以忽略（event generator）
eg_random_generator      # ✗ 可以忽略（event generator）
my_jearm_moveit_config   # ✓ 需要（MoveIt配置）
my_robot_arm_sm          # ✗ 已在独立工作空间
smacc2                   # ✓ 核心框架
smacc2_msgs              # ✓ 消息定义
sr_all_events_go         # ✓ 保留（多事件同步）
sr_conditional           # ✓ 保留（条件判断）
sr_event_countdown       # ✓ 保留（事件计数）
```

## 简化选项

### 选项1: Ultra-Minimal模式（推荐）
**目标**：仅保留框架核心 + state reactors，减少到8-9个包

```bash
# 启用ultra-minimal模式
cd /home/agx/ros2_ws/src/SMACC2
bash scripts/enable_ultra_minimal_mode.sh

# 重新构建
cd /home/agx/ros2_ws
colcon build --symlink-install
```

**保留的包**：
- `smacc2` - 核心框架
- `smacc2_msgs` - 消息定义
- `cl_moveit2z` - MoveIt2客户端
- `cl_keyboard` - 键盘客户端
- `cl_ros2_timer` - 定时器客户端
- `sr_all_events_go` - 状态反应器（多事件同步）
- `sr_conditional` - 状态反应器（条件判断）
- `sr_event_countdown` - 状态反应器（事件计数）
- `my_jearm_moveit_config` - MoveIt配置（自动依赖）

**忽略的包**：
- 所有示例状态机（包括my_robot_arm_sm）
- Event generators (eg_*)
- 性能和开发工具
- 其他客户端库

### 选项2: 仅构建必要包（最快）
不改变COLCON_IGNORE，只构建需要的包：

```bash
cd /home/agx/ros2_ws
colcon build --symlink-install \
  --packages-up-to smacc2 smacc2_msgs cl_moveit2z cl_keyboard cl_ros2_timer \
  sr_all_events_go sr_conditional sr_event_countdown
```

**优点**：
- 构建时间最短
- 不修改仓库结构
- event generators和state reactors仍可用（如果将来需要）

### 选项3: 完全清理构建
如果之前编译过很多包，清理后重新构建：

```bash
cd /home/agx/ros2_ws

# 1. 启用ultra-minimal模式
bash src/SMACC2/scripts/enable_ultra_minimal_mode.sh

# 2. 清理旧构建
rm -rf build/ install/

# 3. 重新构建
colcon build --symlink-install
```

## 优化效果对比

| 模式 | 包数量 | 首次构建时间 | 增量构建时间 | 用途 |
|------|--------|------------|------------|------|
| 完整模式 | 50+ | ~15分钟 | ~3分钟 | SMACC2开发 |
| Minimal模式 | 13 |8-9 | ~4分钟 | <1分钟 | **推荐** |
| 按需构建 | 8-9 | ~4 5-6 | ~3分钟 | <1分钟 | **推荐** |
| 按需构建 | 5-6 | ~3分钟 | <1分钟 | 最灵活 |

## 推荐工作流程

### 方案A：分离的工作空间（当前）
```
/home/agx/ros2_ws          # SMACC2框架（ultra-minimal）
└── src/SMACC2/            # 框架源码（只读）

/home/agx/my_robot_arm_ws  # 应用开发
├── src/
│   ├── my_robot_arm_sm/
│   └── my_robot_arm_cb_library/
```

**构建步骤**：
```bash
# 1. 一次性构建框架（很少需要重建）
cd /home/agx/ros2_ws/src/SMACC2
bash scripts/enable_ultra_minimal_mode.sh
cd /home/agx/ros2_ws
colcon build --symlink-install

# 2. 日常开发（快速迭代）
cd /home/agx/my_robot_arm_ws
source /opt/ros/humble/setup.bash
source /home/agx/ros2_ws/install/setup.bash
colcon build --symlink-install
```

### 方案B：合并工作空间（可选）
如果觉得两个工作空间麻烦，可以将应用移回SMACC2：

```bash
# 移动应用包回SMACC2
mv /home/agx/my_robot_arm_ws/src/* /home/agx/ros2_ws/src/SMACC2/smacc2_sm_reference_library/

# 只构建应用相关包
cd /home/agx/ros2_ws
colcon build --symlink-install \
  --packages-up-to my_robot_arm_sm my_robot_arm_cb_library
```

**优点**：单一工作空间
**缺点**：框架和应用混在一起

## Event Generators和State Reactors说明

### Event Generators (当前已忽略)
- `eg_conditional_generator` - 条件事件生成器
- `eg_random_generator` - 随机事件生成器

**用途**：高级场景中动态生成事件
**你的状态机需要吗**：❌ 不需要（使用直接事件发送）

### State Reactors (当前已忽略)
- `sr_all_events_go` - 所有事件触发
- `sr_conditional` - 条件反应器
- `sr_event_countdown` - 事件计数器

**用途**：状态内的复杂事件处理逻辑
**你的状态机需要吗**：❌ 不需要（使用简单的client behaviors）

## 快速命令参考

```bash
# 查看当前发现的包
colcon list --names-only

# 查看包数量
colcon list --names-only | wc -l

# 启用ultra-minimal模式
bash src/SMACC2/scripts/enable_ultra_minimal_mode.sh

# 恢复所有包（如果需要）
bash src/SMACC2/scripts/disable_minimal_mode.sh

# 只构建框架核心
colcon build --packages-up-to smacc2 smacc2_msgs cl_moveit2z cl_keyboard cl_ros2_timer sr_all_events_go sr_conditional sr_event_countdown

# 清理构建
rm -rf build/ install/
```

## 建议

**立即行动**：
1. ✅ 使用 `enable_ultra_minimal_mode.sh` 减少到8-9个包
2. ✅ 清理旧构建：`rm -rf build/ install/`
3. ✅ 重新构建：`colcon build --symlink-install`
4. ✅ 继续在 `/home/agx/my_robot_arm_ws` 开发应用

**预期效果**：
- 构建时间从8分钟降至4分钟
- 增量构建从2分钟降至<1分钟
- 清晰的框架vs应用分离
- State reactors 可用于将来的高级场景（并行任务、条件判断、批处理）
