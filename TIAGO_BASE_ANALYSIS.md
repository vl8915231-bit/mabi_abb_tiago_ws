# MABI ABB TIAGo 底盘与物理参数说明

本文档记录当前版本为解决 ABB IRB1600 机械臂运动引起底盘滑移所做的结构、惯量和 Gazebo 接触参数调整。

## 关键源码文件

- 机器人入口：`src/tiago_robot/tiago_description/robots/tiago.urdf.xacro`
- ABB 机械臂模型：`src/mabi_description/urdf/irb1600.urdf.xacro`
- ABB 安装座与配重：`src/tiago_robot/tiago_description/urdf/arm/abb_irb1600_mount.urdf.xacro`
- PMB2 底盘主体：`src/pmb2_robot/pmb2_description/urdf/base/base.urdf.xacro`
- 驱动轮 URDF：`src/pmb2_robot/pmb2_description/urdf/wheels/wheel.urdf.xacro`
- 驱动轮 Gazebo 接触：`src/pmb2_robot/pmb2_description/urdf/wheels/wheel.gazebo.xacro`
- 脚轮 Gazebo 接触：`src/pmb2_robot/pmb2_description/urdf/wheels/caster.gazebo.xacro`
- Gazebo world 物理参数：`src/pal_gazebo_worlds/worlds/pal_office.world`

## 原始底盘惯量

PMB2 原始 `base_link` 惯量：

- 质量：`28.26649 kg`
- 惯性原点：`xyz=-0.00000106 0.00000109 0.0000387`
- 惯量：
  - `ixx=0.465408937`
  - `ixy=0.002160024`
  - `ixz=-0.001760255`
  - `iyy=0.483193291`
  - `iyz=-0.000655952`
  - `izz=0.550939703`

## 当前底盘主体惯量

当前 `base_link` 已改为更适合承载 ABB 机械臂的参数：

- 质量：`80.0 kg`
- 惯性原点：`xyz=0.0 0.0 -0.020`
- 惯量：
  - `ixx=1.53`
  - `iyy=1.60`
  - `izz=1.96`
  - 交叉惯量为 `0.0`

该调整用于模拟电池、加固底盘和低位结构质量，不改变外观和碰撞几何。

## ABB 机械臂质量

ABB IRB1600 模型链路质量：

- `IRB1600_base`: `42.0 kg`
- `link_1`: `24.0 kg`
- `link_2`: `18.0 kg`
- `link_3`: `11.0 kg`
- `link_4`: `4.5 kg`
- `link_5`: `2.0 kg`
- `link_6`: `0.8 kg`

ABB 机械臂总质量约为 `102.3 kg`，明显重于原 TIAGo 机械臂，因此需要配重和更强的接触稳定参数。

## ABB 安装座与配重

当前 `mabi-abb` 配置使用：

- `abb_mount_link`: `22.0 kg`
- 中心低位配重 `base_ballast_link`: `75.0 kg`
- 四角低位配重：
  - `base_ballast_front_left_link`: `5.0 kg`
  - `base_ballast_front_right_link`: `5.0 kg`
  - `base_ballast_back_left_link`: `5.0 kg`
  - `base_ballast_back_right_link`: `5.0 kg`

四角配重只包含惯量，不包含视觉和碰撞体，因此不会新增地面接触点。这样可以降低重心、增加抗偏航和抗侧倾惯量，同时避免假轮子造成差速底盘过约束。

## 驱动轮接触参数

当前驱动轮 Gazebo 接触参数：

- `mu1=4.0`
- `mu2=4.0`
- `kp=10000000.0`
- `kd=1000.0`
- `minDepth=0.001`
- `maxVel=0.1`

这些参数让轮地接触更硬、摩擦更强，减少机械臂快速运动时底盘被惯性拖动产生的微滑。

## 驱动轮关节阻尼

当前驱动轮关节：

- `damping=4.0`
- `friction=8.0`

该参数用于提高零速度附近的保持能力。若后续发现底盘行走过于迟滞，可优先将其降低到 `damping=2.0`、`friction=4.0`。

## 脚轮接触参数

当前脚轮保持低摩擦：

- `mu1=0.01`
- `mu2=0.01`

脚轮在当前模型中是固定球形碰撞体，不是真实可转向脚轮。脚轮摩擦不宜调高，否则容易引入粘滑、抖动或差速底盘过约束。

## Gazebo ODE 求解器参数

当前 `pal_office.world` 中的物理参数：

- `iters=100`
- `real_time_update_rate=2000.0`
- `max_step_size=0.0005`

相比原始的 `iters=20`、`max_step_size=0.001`，当前配置物理求解更稳定，但 CPU 占用更高。

## 最终效果

当前配置已验证：

- 机械臂大幅动作时，Gazebo 中底盘滑移问题已基本消除。
- 底盘仍可通过 `/cmd_vel` 正常前进、后退和转向。
- MoveIt 后台和 RViz 可正常启动。

如果后续更换世界、地面材质或机械臂质量，建议优先复查驱动轮接触参数和 ODE 求解器参数。
