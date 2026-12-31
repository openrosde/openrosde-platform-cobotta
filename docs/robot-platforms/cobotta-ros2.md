# COBOTTA on ROS 2

Platform-specific documentation for the [Denso COBOTTA](https://www.denso-wave.com/en/robot/product/collaborative/cobotta.html) on ROS 2 Lyrical Luth within OpenRoSDE, beside the platform `cobotta-ros1` of the same robot on ROS 1 Noetic, which [cobotta-ros1.md](cobotta-ros1.md) describes.

> [!WARNING]
> **On ROS 2, this platform is experimental: it has run in Gazebo only, and never on a real COBOTTA, since its maintainers have no access to one.**
> It holds no driver of the real robot, and its launch files keep their nodes on this machine.
> DENSO WAVE provides no ROS 2 driver for the COBOTTA of the OSS type, which `cobotta-ros1` drives.

## 🔗 External Resources

- GitHub repository (denso_robot_ros2, branch `humble`): [https://github.com/DENSORobot/denso_robot_ros2/tree/humble](https://github.com/DENSORobot/denso_robot_ros2/tree/humble)
- ROS 2 in OpenRoSDE: [https://github.com/openrosde/openrosde/blob/dev/docs/ros2.md](https://github.com/openrosde/openrosde/blob/dev/docs/ros2.md)

## ⚙️ Platform Configuration

Clone this platform into `extensions/` of the core of OpenRoSDE, then switch to the platform on ROS 2:

```shell
git clone https://github.com/openrosde/openrosde-platform-cobotta.git extensions/openrosde-platform-cobotta
bash ./SWITCH-ROBOT-PLATFORM.bash cobotta-ros2
```

| Item      | Value                                                                                                                    |
| --------- | ------------------------------------------------------------------------------------------------------------------------ |
| Image     | `cobotta-ros2-devel`, built from `docker/cobotta-ros2-devel/Dockerfile` on `openrosde-base-ros2`                         |
| Workspace | `ros2/cobotta_colcon_ws/`, with `openrosde_cobotta_launch`, `openrosde_cobotta_behaviors`, and the packages of the maker |
| Panes     | `tmux/cobotta-ros2.panes`, in the layout `default-gazebo`                                                                |
| Domain    | `OPENROSDE_ROS2_DOMAIN_ID=0`, which every machine of the session must share                                              |

DENSO WAVE releases its ROS 2 packages for Humble, so the workspace builds two of them, `denso_robot_descriptions` and `denso_robot_moveit_config`, from the Git submodule `denso_robot_ros2`, pinned at one commit.
The patches of `patches/ros2/cobotta_colcon_ws/src/denso_robot_ros2/` adapt them:

- `0001-run-in-new-gazebo.patch` runs the arm in the Gazebo of Lyrical, from a start pose inside its joint limits.
  It also lets the joints turn backwards, whose smallest speed was 0, and raises their effort limits from 1 to 100, for the simulated arm alone.
- `0002-add-named-states.patch` adds the poses `home` and `up` of the platform on ROS 1 to the SRDF.
- `0003-name-mesh-package.patch` names each mesh by its package, as on ROS 1, so that a client of `rosbridge` on another machine can load the model of the robot.

## 🔀 Name Changes

These names change on ROS 2, so an application that uses one of them needs the new one:

| Name                  | ROS 1                                   | ROS 2                                                                |
| --------------------- | --------------------------------------- | -------------------------------------------------------------------- |
| Launch file of MoveIt | `cobotta_moveit_default_gazebo.launch`  | `cobotta_moveit_default_gazebo.launch.xml`                           |
| Controller of the arm | `/cobotta/arm_controller`               | `/denso_joint_trajectory_controller`                                 |
| Joint states          | `/cobotta/joint_states`                 | `/joint_states`                                                      |
| Robot description     | Parameter `/robot_description`          | Topic `/robot_description`, a latched `std_msgs/msg/String`          |
| SRDF                  | Parameter `/robot_description_semantic` | Topic `/robot_description_semantic`, a latched `std_msgs/msg/String` |
| Action of MoveIt      | `/move_group`                           | `/move_group`, which upstream names `/move_action`                   |
| Gripper               | Shown in Gazebo and RViz                | None, since the ROS 2 description of the robot has no gripper        |

## 🎮 Gazebo Simulation

Open the `tmux` session of the simulation, whose panes start the bringup, RViz, and MoveIt, each after a key press:

```shell
bash ./RUN-TMUX-SESSION.bash "${USER}" default-gazebo
```

Press `l` in each pane, which keeps the simulation on this machine.
The launch files of this platform keep their nodes there after `r` too.

Plan and execute a motion with the panel `MotionPlanning` of RViz, or send a goal to the action `/move_group`.

> [!NOTE]
> The MoveIt settings of DENSO WAVE limit each joint to a small part of its top speed, so a motion between `home` and `up` takes about 23 seconds with its planning at a scaling of 1.
> The panel `MotionPlanning` starts with a scaling of 0.1 for the speed and the acceleration, with which the same motion takes several minutes, so set both to 1 there.

## 🤖 Real Robot

The ROS 2 driver of DENSO WAVE supports its RC8 controllers and the COBOTTA that has one, and its [README](https://github.com/DENSORobot/denso_robot_ros2/blob/humble/README.md) says that it does not support the OSS type.
This platform therefore leaves that driver out, and has no launch file for a real robot.
Use the platform [cobotta-ros1](cobotta-ros1.md) to drive a real COBOTTA of the OSS type.

## 📋 Launch Files Reference

The following launch files are available for the platform (package: `openrosde_cobotta_launch`):

| Launch File                                 | Description                                                             |
| ------------------------------------------- | ----------------------------------------------------------------------- |
| `cobotta_bringup_default_gazebo.launch.xml` | Denso COBOTTA Gazebo simulation, with `gui:=false` for the server alone |
| `cobotta_moveit_default_gazebo.launch.xml`  | MoveIt motion planning in the simulation                                |
| `cobotta_rviz_default.launch.xml`           | RViz visualization                                                      |

## 🧪 FlexBE Behavior

The `openrosde_cobotta_flexbe_behaviors` package provides an example behavior that loops the arm between the poses `home` and `up`, using `SrdfStateToMoveit` of `openrosde_flexbe_states` of the core and `WaitState`.

To start the FlexBE behavior engine and WebUI:

```shell
ros2 launch openrosde_launch flexbe_webui_default.launch.xml
```

Start the bringup and MoveIt, then load the `COBOTTA Example Behavior` behavior in the WebUI and start it.

## 🧪 Continuous Integration

- The CI of the core builds `cobotta-ros2-devel` on the base image of ROS 2 and tests the setup `cobotta-ros2`: it builds the colcon workspace, checks the robot model through `rosbridge`, and resolves every launch entry point of the panes, with the files that it includes and the programs that it runs.
- `ci/check-in-container.bash` then runs `ci/check-ros2-arm.bash` in the container with no network, which starts `ci/cobotta_ros2_check.launch.xml` with the robot in Gazebo without a window.
- `ci/check-ros2-arm.py` checks the controllers, checks that the robot description names each mesh by its package, then plans and executes motions of the arm between `home` and `up` through `/move_group`.

## 📜 Third-Party Software and Licensing

This platform is distributed under the [Apache License 2.0](../../LICENSE), apart from the patches of `patches/ros1/`.
Its colcon workspace builds two packages of a Git submodule of DENSO WAVE:

| Component                                                                               | Source                                                                                                                               | License                                                                           |
| --------------------------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------ | --------------------------------------------------------------------------------- |
| `denso_robot_descriptions` and `denso_robot_moveit_config` of `denso_robot_ros2`        | Git submodule from [https://github.com/DENSORobot/denso_robot_ros2](https://github.com/DENSORobot/denso_robot_ros2), branch `humble` | [Apache-2.0](https://spdx.org/licenses/Apache-2.0.html) (DENSO WAVE INCORPORATED) |
| The patches of `patches/ros2/cobotta_colcon_ws/src/denso_robot_ros2/` (this repository) | [https://github.com/openrosde/openrosde-platform-cobotta](https://github.com/openrosde/openrosde-platform-cobotta)                   | [Apache-2.0](../../LICENSE), as modifications of those packages                   |

The other packages of `denso_robot_ros2` carry the MIT, Apache-2.0, and BSD licenses, and the workspace does not build them.
