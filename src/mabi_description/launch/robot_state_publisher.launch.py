import os

# 启动 robot_state_publisher，并由 mabi.urdf.xacro 生成 robot_description。
from ament_index_python.packages import get_package_share_directory
from launch import LaunchDescription
from launch.actions import DeclareLaunchArgument
from launch.substitutions import Command, LaunchConfiguration
from launch_ros.actions import Node
from launch_ros.parameter_descriptions import ParameterValue


def generate_launch_description():
    description_share = get_package_share_directory('mabi_description')
    robot_xacro = os.path.join(description_share, 'robots', 'mabi.urdf.xacro')

    use_sim_time = LaunchConfiguration('use_sim_time')
    laser_model = LaunchConfiguration('laser_model')
    namespace = LaunchConfiguration('namespace')
    gazebo_version = LaunchConfiguration('gazebo_version')

    robot_description = ParameterValue(
        Command([
            'xacro ', robot_xacro,
            ' use_sim_time:=', use_sim_time,
            ' laser_model:=', laser_model,
            ' namespace:=', namespace,
            ' gazebo_version:=', gazebo_version,
        ]),
        value_type=str,
    )

    return LaunchDescription([
        DeclareLaunchArgument('use_sim_time', default_value='true'),
        DeclareLaunchArgument('laser_model', default_value='sick-571'),
        DeclareLaunchArgument('namespace', default_value=''),
        DeclareLaunchArgument('gazebo_version', default_value='classic'),
        Node(
            package='robot_state_publisher',
            executable='robot_state_publisher',
            output='both',
            parameters=[{
                'use_sim_time': use_sim_time,
                'robot_description': robot_description,
            }],
        ),
    ])
