# MABI ABB TIAGo 仿真运行说明

本文档记录当前工作区的可运行配置和常用测试命令。当前版本基于 ROS 2 Humble、Gazebo Classic 11，并将 TIAGo/PMB2 底盘与 ABB IRB1600 机械臂组合为 `arm_type:=mabi-abb`。

## 当前状态

- ROS 发行版：Humble
- 仿真器：Gazebo Classic 11
- 底盘：PMB2 差速底盘
- 机械臂：ABB IRB1600，6 自由度
- MoveIt 配置：`tiago_moveit_config` 中的 `mabi-abb` 配置
- 底盘控制器：`mobile_base_controller`
- 机械臂控制器：`arm_controller`
- Gazebo GUI：已强制使用 `QT_QPA_PLATFORM=xcb`，用于规避 Wayland 下 `gzclient` 打不开的问题

## 启动 Gazebo 和 MoveIt 后台

终端 1：

```bash
source /opt/ros/humble/setup.bash
source ~/mabi_abb_tiago_ws/install/setup.bash

ros2 launch tiago_gazebo tiago_gazebo.launch.py \
  base_type:=pmb2 \
  arm_type:=mabi-abb \
  end_effector:=no-end-effector \
  ft_sensor:=no-ft-sensor \
  camera_model:=no-camera \
  is_public_sim:=True \
  gzclient:=True \
  moveit:=True \
  rviz:=False \
  navigation:=False \
  tuck_arm:=False
```

看到下面日志表示 MoveIt 后台已就绪：

```text
You can start planning now!
```

## 打开 MoveIt RViz 界面

终端 2：

```bash
source /opt/ros/humble/setup.bash
source ~/mabi_abb_tiago_ws/install/setup.bash

ros2 launch tiago_moveit_config moveit_rviz.launch.py \
  base_type:=pmb2 \
  arm_type:=mabi-abb \
  end_effector:=no-end-effector \
  ft_sensor:=no-ft-sensor \
  camera_model:=no-camera \
  use_sim_time:=True
```

注意：`moveit:=True` 只启动 `move_group` 后台服务，不会自动打开 RViz。MoveIt 操作界面在 RViz 的 `MotionPlanning` 面板中。

## 检查控制器

```bash
source /opt/ros/humble/setup.bash
source ~/mabi_abb_tiago_ws/install/setup.bash

ros2 control list_controllers
```

当前正常状态应包含：

```text
joint_state_broadcaster active
mobile_base_controller active
arm_controller active
```

## 底盘移动测试

当前工程中 `twist_mux` 会向 `/mobile_base_controller/cmd_vel_unstamped` 发布控制器输入，因此人工测试应向 `twist_mux` 的输入 `/cmd_vel` 发布速度。

前进：

```bash
timeout 3 ros2 topic pub -r 10 /cmd_vel geometry_msgs/msg/Twist \
"{linear: {x: 0.2, y: 0.0, z: 0.0}, angular: {x: 0.0, y: 0.0, z: 0.0}}"
```

后退：

```bash
timeout 3 ros2 topic pub -r 10 /cmd_vel geometry_msgs/msg/Twist \
"{linear: {x: -0.2, y: 0.0, z: 0.0}, angular: {x: 0.0, y: 0.0, z: 0.0}}"
```

左转：

```bash
timeout 3 ros2 topic pub -r 10 /cmd_vel geometry_msgs/msg/Twist \
"{linear: {x: 0.0, y: 0.0, z: 0.0}, angular: {x: 0.0, y: 0.0, z: 0.5}}"
```

右转：

```bash
timeout 3 ros2 topic pub -r 10 /cmd_vel geometry_msgs/msg/Twist \
"{linear: {x: 0.0, y: 0.0, z: 0.0}, angular: {x: 0.0, y: 0.0, z: -0.5}}"
```

停止：

```bash
ros2 topic pub --once /cmd_vel geometry_msgs/msg/Twist \
"{linear: {x: 0.0, y: 0.0, z: 0.0}, angular: {x: 0.0, y: 0.0, z: 0.0}}"
```

## 观察底盘滑移

```bash
ros2 topic echo /mobile_base_controller/odom
```

机械臂动作时如果底盘没有主动发送 `/cmd_vel`，理想情况下 `/mobile_base_controller/odom` 的位姿变化应非常小。

## 机械臂大幅运动测试

以下命令直接发送到 `arm_controller`，不经过 MoveIt 碰撞规划。测试时请观察 Gazebo，确认没有穿模或异常抖动。

左右大摆动：

```bash
ros2 action send_goal /arm_controller/follow_joint_trajectory \
  control_msgs/action/FollowJointTrajectory \
  "{trajectory: {joint_names: [joint_1, joint_2, joint_3, joint_4, joint_5, joint_6], points: [
    {positions: [0.0, 0.2, -1.0, 0.0, 0.8, 0.0], time_from_start: {sec: 2, nanosec: 0}},
    {positions: [1.5, 0.7, -2.0, 1.8, -1.0, 2.0], time_from_start: {sec: 5, nanosec: 0}},
    {positions: [-1.5, 0.7, -2.0, -1.8, 1.0, -2.0], time_from_start: {sec: 8, nanosec: 0}},
    {positions: [0.0, 0.2, -1.0, 0.0, 0.8, 0.0], time_from_start: {sec: 11, nanosec: 0}}
  ]}}"
```

更快摆动：

```bash
ros2 action send_goal /arm_controller/follow_joint_trajectory \
  control_msgs/action/FollowJointTrajectory \
  "{trajectory: {joint_names: [joint_1, joint_2, joint_3, joint_4, joint_5, joint_6], points: [
    {positions: [1.8, 0.9, -2.4, 2.4, -1.2, 3.0], time_from_start: {sec: 2, nanosec: 0}},
    {positions: [-1.8, 0.9, -2.4, -2.4, 1.2, -3.0], time_from_start: {sec: 4, nanosec: 0}},
    {positions: [1.2, -0.6, -0.6, 2.8, 1.5, 4.0], time_from_start: {sec: 6, nanosec: 0}},
    {positions: [0.0, 0.0, -1.0, 0.0, 0.8, 0.0], time_from_start: {sec: 9, nanosec: 0}}
  ]}}"
```

回中姿态：

```bash
ros2 action send_goal /arm_controller/follow_joint_trajectory \
  control_msgs/action/FollowJointTrajectory \
  "{trajectory: {joint_names: [joint_1, joint_2, joint_3, joint_4, joint_5, joint_6], points: [
    {positions: [0.0, 0.0, -1.0, 0.0, 0.8, 0.0], time_from_start: {sec: 4, nanosec: 0}}
  ]}}"
```

## 备注

- 当前物理参数已针对“机械臂大幅运动时底盘不滑移，同时底盘仍可正常移动”调过。
- 修改 URDF、Xacro 或 world 文件后需要重启 Gazebo 才会生效。
- 当前 `install/` 使用 symlink install，源码文件改动会直接反映到安装空间。
