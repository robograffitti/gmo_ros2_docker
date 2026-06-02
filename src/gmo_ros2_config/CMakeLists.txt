cmake_minimum_required(VERSION 3.8)
project(gmo_ros2_config)

find_package(ament_cmake REQUIRED)

ament_environment_hooks(
  "${CMAKE_CURRENT_SOURCE_DIR}/env-hooks/${PROJECT_NAME}.sh.in"
)

install(
  DIRECTORY config
  DESTINATION share/${PROJECT_NAME}
)

ament_package()