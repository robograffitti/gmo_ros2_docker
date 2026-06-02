#!/usr/bin/env bash
set -e

ROS_WS=${ROS_WS:-/workspaces/gmo_ros2_docker}

mkdir -p "$ROS_WS/src" "$ROS_WS/build" "$ROS_WS/install" "$ROS_WS/log"

if [ -f "/opt/ros/${ROS_DISTRO:-humble}/setup.bash" ]; then
  source "/opt/ros/${ROS_DISTRO:-humble}/setup.bash"
fi

if [ -f "$ROS_WS/install/setup.bash" ]; then
  source "$ROS_WS/install/setup.bash"
fi

exec "$@"