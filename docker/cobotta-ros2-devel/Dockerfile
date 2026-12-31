# General guidelines and recommendations for writing 'Dockerfile':
# https://docs.docker.com/engine/userguide/eng-image/dockerfile_best-practices/

################################################################################

# Inherit from the OpenRoSDE base image of ROS 2 which provides all common tools.
ARG OPENROSDE_BASE_IMAGE=ghcr.io/openrosde/openrosde-base-ros2:main
FROM ${OPENROSDE_BASE_IMAGE}

################################################################################

# Install the COBOTTA robot ROS 2 dependencies.
# https://github.com/DENSORobot/denso_robot_ros2/tree/humble

# Gather the dependencies of the simulated robot from the ROS 2 repositories: the controllers, the simulation in Gazebo, and the motion planning.
RUN apt-get update && apt-get install -y --no-install-recommends \
  ros-lyrical-gz-ros2-control \
  ros-lyrical-moveit \
  ros-lyrical-ros2-control \
  ros-lyrical-ros2-controllers \
  && apt-get clean && rm -rf /var/lib/apt/lists/*

# Build only the description and the MoveIt settings of 'denso_robot_ros2', the packages that the simulation needs.
# Leave out its driver, which talks to the standard COBOTTA and to the industrial robots of DENSO WAVE rather than to the COBOTTA OSS type of this platform, and its launch files, which start Gazebo Classic.
COPY <<'EOF' /opt/openrosde/cobotta/colcon-defaults.yaml
build:
  packages-ignore:
    - bcap_core
    - bcap_service
    - bcap_service_interfaces
    - denso_robot_bringup
    - denso_robot_control
    - denso_robot_core
    - denso_robot_core_interfaces
    - denso_robot_description_installer
    - denso_robot_moveit_demo
EOF
ENV COLCON_DEFAULTS_FILE=/opt/openrosde/cobotta/colcon-defaults.yaml

################################################################################

# Set the platform identifier as an environment variable.
ARG OPENROSDE_ROBOT_PLATFORM=cobotta-ros2
ENV OPENROSDE_ROBOT_PLATFORM=${OPENROSDE_ROBOT_PLATFORM}

# Pass variables for version traceability.
ARG OPENROSDE_DOCKERFILE_COMMIT_SHORT_SHA
ENV OPENROSDE_DOCKER_IMAGE_VERSION=${OPENROSDE_DOCKERFILE_COMMIT_SHORT_SHA}
