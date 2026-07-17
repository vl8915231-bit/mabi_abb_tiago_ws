# TIAGo MoveIt! Config

## MABI ABB MoveIt 中文备注

本工作区新增 `mabi-abb` MoveIt 配置，用于 ABB IRB1600 六轴机械臂。

常用启动方式：

```bash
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

MoveIt RViz 需要单独启动：

```bash
ros2 launch tiago_moveit_config moveit_rviz.launch.py \
  base_type:=pmb2 \
  arm_type:=mabi-abb \
  end_effector:=no-end-effector \
  ft_sensor:=no-ft-sensor \
  camera_model:=no-camera \
  use_sim_time:=True
```

关键配置文件：

- SRDF：`config/srdf/tiago.srdf.xacro`
- 控制器映射：`config/controllers/controllers_mabi-abb.yaml`
- 关节限位：`config/joint_limits.yaml`
- 运动学参数：`config/kinematics_kdl.yaml`

This package contains the MoveIt! config files for all possible TIAGo configurations (end effectors, force torque sensors..).

To make maintenance easier, there are templates of the files that differ between configurations. To understand how this template works please read https://github.com/pal-robotics/tiago_robot/ readme.



## Running the setup assistant

If you need to modify the setup assistant, you'll need to:

1. Provide arguments to the xacro file to get the variant of TIAGo that you need. For MoveIt! the parameters may need to modify are `arm`, `end_effector` and `ft_sensor`.
2. Create (or softlnk) a SRDF file at `config/tiago.srdf` if you want to load existing moveit configuration. The SRDF files used are in `config/srdf`, and only changes in that directory will not reflect on the robot.

Make sure that after running to reflect the changes in the auto generated files.
