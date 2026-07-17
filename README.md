# MABI ABB TIAGo ROS 2 仿真工作区

这是一个基于 ROS 2 Humble 和 Gazebo Classic 11 的 TIAGo/PMB2 + ABB IRB1600 仿真工作区。当前版本新增 `arm_type:=mabi-abb`，用于在 PMB2/TIAGo 底盘上挂载 ABB IRB1600 六轴机械臂，并针对机械臂大幅运动时的底盘滑移问题做了物理参数稳定化。

## 当前特性

- ROS 2 Humble
- Gazebo Classic 11
- PMB2 差速底盘
- ABB IRB1600 六轴机械臂
- MoveIt 规划配置
- Gazebo ros2_control 控制器
- 已优化底盘质量、配重、驱动轮接触和 ODE 求解参数
- 机械臂快速运动时底盘基本不再被动滑移，底盘仍可正常移动

## 主要文档

- 运行说明：`TIAGO_ENVIRONMENT_AND_RUN_REPORT.md`
- 底盘和物理参数说明：`TIAGO_BASE_ANALYSIS.md`

## 启动 Gazebo 和 MoveIt 后台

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

## 打开 MoveIt RViz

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

## 底盘测试

当前底盘人工速度测试应发布到 `/cmd_vel`，不要直接发布到 `/mobile_base_controller/cmd_vel_unstamped`，因为该话题由 `twist_mux` 输出。

```bash
timeout 3 ros2 topic pub -r 10 /cmd_vel geometry_msgs/msg/Twist \
"{linear: {x: 0.2, y: 0.0, z: 0.0}, angular: {x: 0.0, y: 0.0, z: 0.0}}"
```

停止：

```bash
ros2 topic pub --once /cmd_vel geometry_msgs/msg/Twist \
"{linear: {x: 0.0, y: 0.0, z: 0.0}, angular: {x: 0.0, y: 0.0, z: 0.0}}"
```

## 关键改动位置

- ABB 描述包：`src/mabi_description`
- ABB 安装座和配重：`src/tiago_robot/tiago_description/urdf/arm/abb_irb1600_mount.urdf.xacro`
- MoveIt 配置：`src/tiago_moveit_config`
- 底盘惯量：`src/pmb2_robot/pmb2_description/urdf/base/base.urdf.xacro`
- 驱动轮接触：`src/pmb2_robot/pmb2_description/urdf/wheels/wheel.gazebo.xacro`
- Gazebo world 物理求解器：`src/pal_gazebo_worlds/worlds/pal_office.world`

## 备注

本仓库是一个实验和调参版本，重点是验证重型 ABB 机械臂挂载到移动底盘后的 Gazebo 物理稳定性。修改 URDF、Xacro 或 world 文件后，需要重启 Gazebo 才会生效。
