cmake_minimum_required(VERSION 3.8)
project(mabi_description)

find_package(ament_cmake REQUIRED)

install(
  DIRECTORY launch meshes robots ros2_control urdf rviz
  DESTINATION share/${PROJECT_NAME}
  PATTERN "__pycache__" EXCLUDE
)

ament_package()
