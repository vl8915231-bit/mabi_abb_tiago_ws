#!/usr/bin/env bash
set -euo pipefail

WS=${WS:-$HOME/mabi_abb_tiago_ws}
THRESHOLD_XY=${THRESHOLD_XY:-0.005}
THRESHOLD_YAW_DEG=${THRESHOLD_YAW_DEG:-1.0}

source /opt/ros/humble/setup.bash
source "$WS/install/setup.bash"

export ROS_LOG_DIR=${ROS_LOG_DIR:-/tmp/mabi_abb_tiago_ros_logs}
mkdir -p "$ROS_LOG_DIR"

echo "[mabi_abb] Start Gazebo in one terminal, then MoveIt/RViz in another if desired:"
echo "  ros2 launch tiago_gazebo tiago_gazebo.launch.py base_type:=pmb2 arm_type:=mabi-abb end_effector:=no-end-effector ft_sensor:=no-ft-sensor camera_model:=no-camera use_rviz:=false"
echo "  ros2 launch tiago_moveit_config move_group.launch.py base_type:=pmb2 arm_type:=mabi-abb end_effector:=no-end-effector ft_sensor:=no-ft-sensor camera_model:=no-camera use_sim_time:=true"
echo

get_pose() {
  ros2 topic echo /ground_truth_odom nav_msgs/msg/Odometry --once --field pose.pose 2>/dev/null | awk '
    /x:/ && ++x_seen==1 {x=$2}
    /y:/ && ++y_seen==1 {y=$2}
    /z:/ && ++z_seen==2 {zq=$2}
    /w:/ && ++w_seen==1 {w=$2}
    END {printf "%s %s %s %s
", x, y, zq, w}'
}

send_goal() {
  local positions="$1"
  ros2 action send_goal /arm_controller/follow_joint_trajectory control_msgs/action/FollowJointTrajectory     "{trajectory: {joint_names: [joint_1, joint_2, joint_3, joint_4, joint_5, joint_6], points: [{positions: ${positions}, time_from_start: {sec: 4}}]}}" >/tmp/mabi_abb_arm_goal.log
}

if ! ros2 topic list | grep -q '^/ground_truth_odom$'; then
  echo "ERROR: /ground_truth_odom is not available. Start Gazebo first." >&2
  exit 2
fi

read x0 y0 z0 w0 < <(get_pose)
echo "initial base pose: x=$x0 y=$y0 qz=$z0 qw=$w0"

send_goal '[0.0, 0.0, 0.0, 0.0, 0.0, 0.0]'
sleep 1
send_goal '[1.57, 0.0, 0.0, 0.0, 0.0, 0.0]'
sleep 1
send_goal '[0.0, 0.9, -1.2, 0.0, 0.8, 0.0]'
sleep 1
send_goal '[1.2, 0.6, -1.4, 1.0, 0.6, 1.57]'
sleep 1

read x1 y1 z1 w1 < <(get_pose)
python3 - <<PY2
import math, sys
x0=float('$x0'); y0=float('$y0'); z0=float('$z0'); w0=float('$w0')
x1=float('$x1'); y1=float('$y1'); z1=float('$z1'); w1=float('$w1')
xy=math.hypot(x1-x0, y1-y0)
yaw0=math.atan2(2*w0*z0, 1-2*z0*z0)
yaw1=math.atan2(2*w1*z1, 1-2*z1*z1)
dyaw=abs((yaw1-yaw0+math.pi)%(2*math.pi)-math.pi)
print(f"final base pose: x={x1:.6f} y={y1:.6f} qz={z1:.6f} qw={w1:.6f}")
print(f"base displacement: {xy:.6f} m")
print(f"base yaw change: {math.degrees(dyaw):.6f} deg")
if xy < float('$THRESHOLD_XY') and math.degrees(dyaw) < float('$THRESHOLD_YAW_DEG'):
    print('STABLE: PASS')
else:
    print('STABLE: FAIL')
    sys.exit(1)
PY2
