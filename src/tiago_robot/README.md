# TIAGo robot

## MABI ABB TIAGo 中文备注

本工作区新增并默认使用 `arm_type:=mabi-abb`，用于在 PMB2/TIAGo 底盘上挂载 ABB IRB1600 六轴机械臂。

关键改动位置：

- ABB 安装座和低位配重：`tiago_description/urdf/arm/abb_irb1600_mount.urdf.xacro`
- 机器人入口和 `mabi-abb` 选项：`tiago_description/robots/tiago.urdf.xacro`
- Gazebo/ros2_control 机械臂接口：`tiago_description/ros2_control/ros2_control.urdf.xacro`
- 默认配置选项：`tiago_description/config/tiago_configuration.yaml`

当前版本已针对“机械臂大幅运动时底盘微滑”做过物理稳定化：底盘质量和惯量提高，ABB 安装座增加低位分布式配重，驱动轮轮地接触和 Gazebo ODE 求解参数也已调整。完整参数记录见工作区根目录 `TIAGO_BASE_ANALYSIS.md`。

This package contains the description, controllers and bringup for all possible TIAGo configurations (end effectors, force torque sensors..).

To make maintenance easier, the `tiago.urdf.xacro` takes arguments that specify whether the robot has an arm or not, the end effector type, force torque sensor, laser model and many other parameters.

The other configuration files that differ between robot configurations are generated from template files.

The templates are written using [empy](https://pypi.org/project/empy/) and have the extension `.em`. 

To regenerate a group of files, you must execute `ros2 run tiago_bringup regen_em_file.py EM_FILE_NAME` from the directory where the `.em` file is.
