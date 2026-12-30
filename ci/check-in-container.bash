#!/bin/bash

# This script checks the COBOTTA platform inside the container of a setup that runs it, as part of the CI of OpenRoSDE.
# 'ci/run-extension-checks.bash' of OpenRoSDE runs it once the workspaces of the setup are built and sourced, in a container without any network.
# It checks that every bringup of 'openrosde_cobotta_launch' loads the URDF on its own, with 'roslaunch --dump-params', which starts no node.
# Each bringup starts 'robot_state_publisher' as a required node, which exits without '/robot_description' and stops the whole bringup, the driver included.
#
# Usage: bash ./ci/check-in-container.bash <robot-setup>
#
# <robot-setup>: The setup whose container runs the check, such as 'cobotta-ros1'.

################################################################################

# Find the package of the platform in the sourced workspaces.
OPENROSDE_COBOTTA_LAUNCH_DIR="$(rospack find openrosde_cobotta_launch)"
if [ -z "${OPENROSDE_COBOTTA_LAUNCH_DIR}" ]; then
  echo "Error: The package 'openrosde_cobotta_launch' is not in the sourced workspaces of the setup '$1'."
  exit 1
fi
echo "Checking the COBOTTA platform in the setup '$1'."

################################################################################

# Check that the parameters of every bringup hold the URDF, for each type of gripper, and remember the ones that fail.
OPENROSDE_COBOTTA_FAILED_CHECKS=""
for OPENROSDE_COBOTTA_LAUNCH_FILE in "${OPENROSDE_COBOTTA_LAUNCH_DIR}"/launch/cobotta_bringup_*.launch; do
  for OPENROSDE_COBOTTA_GRIPPER_TYPE in none parallel vacuum; do
    OPENROSDE_COBOTTA_CHECK_NAME="$(basename "${OPENROSDE_COBOTTA_LAUNCH_FILE}") gripper_type:=${OPENROSDE_COBOTTA_GRIPPER_TYPE}"
    if roslaunch --dump-params "${OPENROSDE_COBOTTA_LAUNCH_FILE}" "gripper_type:=${OPENROSDE_COBOTTA_GRIPPER_TYPE}" < /dev/null | grep -q -e "^/robot_description: .*<"; then
      echo "Found the URDF in the parameters of '${OPENROSDE_COBOTTA_CHECK_NAME}'."
    else
      echo "Error: '${OPENROSDE_COBOTTA_CHECK_NAME}' does not load '/robot_description'."
      OPENROSDE_COBOTTA_FAILED_CHECKS="${OPENROSDE_COBOTTA_FAILED_CHECKS}"$'\n'"  - ${OPENROSDE_COBOTTA_CHECK_NAME}"
    fi
  done
done

################################################################################

# Report the result, and fail if any check failed.
if [ -n "${OPENROSDE_COBOTTA_FAILED_CHECKS}" ]; then
  echo "These checks of the COBOTTA platform failed:${OPENROSDE_COBOTTA_FAILED_CHECKS}"
  exit 1
fi
echo "Every check of the COBOTTA platform passed."
