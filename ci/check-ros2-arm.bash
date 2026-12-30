#!/bin/bash

# This script checks that the COBOTTA runs on ROS 2 with its controllers and MoveIt, as part of the CI of OpenRoSDE.
# It starts 'ci/cobotta_ros2_check.launch.xml', with the robot in Gazebo without a window.
# The ROS client 'ci/check-ros2-arm.py' then checks the controllers, and plans and executes motions of the arm through '/move_group'.
# It starts nothing in a container with a network interface other than the loopback that is up, so that only the simulated robot can move, as in the container of the CI, which is disconnected from every network before any check runs.
# 'ci/check-no-motion.bash' of the core allows its launch file, since 'ci/allowed-simulation-launches.txt' names it.
#
# Usage: bash ./ci/check-ros2-arm.bash [timeout]
#
# [timeout]: Seconds that each step of the check may wait for the nodes.
#            Default value is '120'.

################################################################################

# Resolve the folder of the checks, and name the timeout.
OPENROSDE_COBOTTA_CI_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
OPENROSDE_COBOTTA_CHECK_TIMEOUT="$1"
if [ -z "${OPENROSDE_COBOTTA_CHECK_TIMEOUT}" ]; then
  OPENROSDE_COBOTTA_CHECK_TIMEOUT=120
fi

# Refuse to start any node while a network interface other than the loopback is up, whose flags carry 'IFF_UP' (0x1).
# An entry of '/sys/class/net/' without flags, such as 'bonding_masters', is no interface.
for OPENROSDE_COBOTTA_NETWORK_INTERFACE_DIR in /sys/class/net/*; do
  OPENROSDE_COBOTTA_NETWORK_INTERFACE="$(basename "${OPENROSDE_COBOTTA_NETWORK_INTERFACE_DIR}")"
  if [ "${OPENROSDE_COBOTTA_NETWORK_INTERFACE}" = "lo" ] || [ ! -f "${OPENROSDE_COBOTTA_NETWORK_INTERFACE_DIR}/flags" ]; then
    continue
  fi
  if (( $(cat "${OPENROSDE_COBOTTA_NETWORK_INTERFACE_DIR}/flags") & 0x1 )); then
    echo "Error: The network interface '${OPENROSDE_COBOTTA_NETWORK_INTERFACE}' is up, so this check starts no node: run it in a container without network, as the CI does."
    exit 1
  fi
done

################################################################################

# Keep the discovery of ROS 2 on the loopback, in a domain of its own, apart from the nodes that an earlier check of the job left.
export ROS_AUTOMATIC_DISCOVERY_RANGE=LOCALHOST
export ROS_DOMAIN_ID=77
unset ROS_STATIC_PEERS

# Start the robot in a process group of its own, run the client against it, print the end of its log when the check failed, before the shutdown fills it, and stop every node of the launch file by stopping the group.
echo "Starting the COBOTTA on ROS 2 in Gazebo, with no network..."
OPENROSDE_COBOTTA_EXIT_CODE=0
OPENROSDE_COBOTTA_LAUNCH_LOG_FILE="$(mktemp "/tmp/openrosde-cobotta-XXXXXX.log")"
setsid ros2 launch "${OPENROSDE_COBOTTA_CI_DIR}/cobotta_ros2_check.launch.xml" < /dev/null > "${OPENROSDE_COBOTTA_LAUNCH_LOG_FILE}" 2>&1 &
OPENROSDE_COBOTTA_LAUNCH_PID=$!
timeout "$((OPENROSDE_COBOTTA_CHECK_TIMEOUT * 3))" python3 "${OPENROSDE_COBOTTA_CI_DIR}/check-ros2-arm.py" --timeout "${OPENROSDE_COBOTTA_CHECK_TIMEOUT}" || OPENROSDE_COBOTTA_EXIT_CODE=1
if [ "${OPENROSDE_COBOTTA_EXIT_CODE}" -ne 0 ]; then
  echo "End of the log of 'ci/cobotta_ros2_check.launch.xml':"
  tail -n 80 "${OPENROSDE_COBOTTA_LAUNCH_LOG_FILE}"
fi
kill -INT -- "-${OPENROSDE_COBOTTA_LAUNCH_PID}" > /dev/null 2>&1
for _ in $(seq 1 30); do
  kill -0 -- "-${OPENROSDE_COBOTTA_LAUNCH_PID}" > /dev/null 2>&1 || break
  sleep 1
done
kill -KILL -- "-${OPENROSDE_COBOTTA_LAUNCH_PID}" > /dev/null 2>&1
rm -f "${OPENROSDE_COBOTTA_LAUNCH_LOG_FILE}"
exit "${OPENROSDE_COBOTTA_EXIT_CODE}"
