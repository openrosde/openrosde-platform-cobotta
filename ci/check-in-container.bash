#!/bin/bash

# This script runs the checks of the COBOTTA platform inside the container of a setup, as part of the CI of OpenRoSDE.
# 'ci/run-extension-checks.bash' of the core runs it once the workspaces of the setup are built and sourced, in the container that 'ci/test-ros-workspaces.bash' disconnected from every network.
#
# Usage: bash ./ci/check-in-container.bash <robot-setup>
#
# <robot-setup>: The setup that the CI tests, which activates this platform, such as 'cobotta-ros1' or 'cobotta-ros2'.

################################################################################

# Resolve the folder of the checks.
OPENROSDE_COBOTTA_CI_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Check the COBOTTA on each version of ROS in its own setup, since a setup of another platform may still activate this repository.
case "$1" in
  cobotta-ros1)
    bash "${OPENROSDE_COBOTTA_CI_DIR}/check-ros1-bringups.bash" "$1"
    ;;
  cobotta-ros2)
    bash "${OPENROSDE_COBOTTA_CI_DIR}/check-ros2-arm.bash"
    ;;
  *)
    echo "Skipping the checks of the COBOTTA, since the setup is '$1'."
    ;;
esac
