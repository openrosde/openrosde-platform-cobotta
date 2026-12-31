# COBOTTA

Platform-specific documentation for the [Denso COBOTTA](https://www.denso-wave.com/en/robot/product/collaborative/cobotta.html) within OpenRoSDE.

## 🔗 External Resources

- Product page: [https://www.denso-wave.com/en/robot/product/collaborative/cobotta.html](https://www.denso-wave.com/en/robot/product/collaborative/cobotta.html)
- GitHub repository (denso_cobotta_ros): [https://github.com/DENSORobot/denso_cobotta_ros](https://github.com/DENSORobot/denso_cobotta_ros)
- Official documentation: [https://densorobot.github.io/docs/denso_cobotta_ros/](https://densorobot.github.io/docs/denso_cobotta_ros/)

## 🔩 Hardware Overview

The Denso COBOTTA platform consists of the following components:

- **Robot:** Denso COBOTTA collaborative robot arm (6-DOF), in its OSS edition.
- **Control computer:** The computer inside the arm, on which Ubuntu is installed.
- **Gripper:** Parallel gripper (default), vacuum gripper, or none.
- **Connection:** `/dev/denso_cobotta`, the device of the `denso_cobotta` kernel module on the computer inside the arm.

> [!IMPORTANT]
> `denso_cobotta_ros` drives the OSS edition only, which is sold without an operating system, as its issue 5 explains: [https://github.com/DENSORobot/denso_cobotta_ros/issues/5](https://github.com/DENSORobot/denso_cobotta_ros/issues/5).
> The standard edition needs `denso_robot_ros` instead, which this platform does not include: [https://github.com/DENSORobot/denso_robot_ros](https://github.com/DENSORobot/denso_robot_ros).

## ⚙️ Platform Configuration

Clone this platform into `extensions/` of the core of OpenRoSDE, then switch to the Denso COBOTTA platform:

```shell
git clone https://github.com/openrosde/openrosde-platform-cobotta.git extensions/openrosde-platform-cobotta
bash ./SWITCH-ROBOT-PLATFORM.bash cobotta-ros1
```

> [!NOTE]
> The switch creates the `.env.custom` file of the core with the Denso COBOTTA configuration of `env/cobotta-ros1.env`, then clones the Git submodules of every extension and applies their patches.

## 🌐 Network Configuration

For the real robot, OpenRoSDE runs on the computer inside the arm, where the driver reaches the robot via the `denso_cobotta` kernel module.
No network configuration is required, as `OPENROSDE_ROBOT_HOSTNAME` is not applicable for this platform.

## 🚀 Gazebo Simulation

Start the Denso COBOTTA Gazebo simulation using the `tmux` session of the platform:

```shell
bash ./RUN-TMUX-SESSION.bash "${USER}" default-gazebo
```

Or start the launch files manually in the Docker container:

```shell
roslaunch openrosde_cobotta_launch cobotta_bringup_default_gazebo.launch
roslaunch openrosde_cobotta_launch cobotta_moveit_default_gazebo.launch
roslaunch openrosde_cobotta_launch cobotta_rviz_default.launch
```

> [!NOTE]
> The Gazebo simulation uses `gripper_type:=parallel` by default.
> The parallel gripper is displayed in Gazebo and RViz.
> The gripper is visual-only in simulation, as the `cobotta/gripper_action` server that drives it is only available on the real robot.
> The simulation runs on the Ubuntu development machine.

## 🤖 Real Robot Operation

> [!CAUTION]
> The driver turns the motors on as soon as it starts, and MoveIt moves the arm that it finds, so keep a person by the emergency stop.

> [!IMPORTANT]
> Run the commands of this section on the computer inside the arm, since `/dev/denso_cobotta` exists on no other machine.
> The `denso_cobotta` kernel module must be loaded on the host machine before starting the driver.
> It is the "COBOTTA driver for Linux" that the [Getting Started](https://densorobot.github.io/docs/denso_cobotta_ros/getting_started-melodic.html) page of DENSO asks for, and OpenRoSDE does not install it.
> Perform the CALSET (calibration set) procedure in the Docker container, as described in the [official documentation](https://densorobot.github.io/docs/denso_cobotta_ros/quickstart_on_moveit.html#calset), before running the robot for the first time.
> The driver keeps the result in `/tmp/cobotta_parameters.yaml` of the container, so perform the CALSET again whenever the container has been removed, such as after a new build of the image or a switch of platform.
> The bringup prints `Success to apply the CALSET data.` when it finds the result.
> When it prints `Cannot read /tmp/cobotta_parameters.yaml.` instead, the joint angles are not corrected, so perform the CALSET before moving the arm.
> The real robot bringup uses `gripper_type:=parallel` by default.
> The parallel gripper driver is started automatically.

Start the Denso COBOTTA real robot using the `tmux` session of the platform:

```shell
bash ./RUN-TMUX-SESSION.bash "${USER}" default-realworld
```

Or start the launch files manually in the Docker container:

```shell
roslaunch openrosde_cobotta_launch cobotta_bringup_default_realworld.launch
roslaunch openrosde_cobotta_launch cobotta_moveit_default_realworld.launch
roslaunch openrosde_cobotta_launch cobotta_rviz_default.launch
```

## 📋 Launch Files Reference

The following launch files are available for the Denso COBOTTA platform (package: `openrosde_cobotta_launch`):

| Launch File | Description |
| --- | --- |
| `cobotta_bringup_default_gazebo.launch` | Denso COBOTTA Gazebo simulation (without MoveIt and RViz) |
| `cobotta_bringup_default_realworld.launch` | Denso COBOTTA real robot driver and controllers (without MoveIt and RViz) |
| `cobotta_moveit_default_gazebo.launch` | MoveIt motion planning (Gazebo) |
| `cobotta_moveit_default_realworld.launch` | MoveIt motion planning (real robot) |
| `cobotta_rviz_default.launch` | RViz visualization (both Gazebo and real robot) |

## 🧪 FlexBE Behavior

The `openrosde_cobotta_flexbe_behaviors` package provides an example behavior that loops the arm between the `home` and `up` SRDF named states using `SrdfStateToMoveit` and `WaitState`.

To start the FlexBE behavior engine and app:

```shell
roslaunch openrosde_launch flexbe_app_default.launch
```

Load the `COBOTTA Example Behavior` behavior in the FlexBE App and press **Start**.

> [!CAUTION]
> The behavior moves the arm as soon as it starts, so start it on the real robot only with a person standing by the arm.
> It is **experimental** and currently has known issues in the Gazebo simulation.

## 📜 Third-Party Software and Licensing

This platform is distributed under the [Apache License 2.0](../../LICENSE), apart from the patches of `patches/ros1/`.
Its Catkin workspace builds the driver of DENSO WAVE as a Git submodule, which the patches modify:

| Component                                                                                     | Source                                                                                                                                        | License                                                                                          |
| --------------------------------------------------------------------------------------------- | --------------------------------------------------------------------------------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------ |
| `denso_cobotta_ros`                                                                           | Git submodule from [https://github.com/DENSORobot/denso_cobotta_ros](https://github.com/DENSORobot/denso_cobotta_ros), branch `melodic-devel` | [GPL-2.0-or-later](https://spdx.org/licenses/GPL-2.0-or-later.html) (DENSO WAVE INCORPORATED)    |
| The four patches of `patches/ros1/cobotta_catkin_ws/src/denso_cobotta_ros/` (this repository) | [https://github.com/openrosde/openrosde-platform-cobotta](https://github.com/openrosde/openrosde-platform-cobotta)                            | [GPL-2.0-or-later](../../LICENSES/GPL-2.0-or-later.txt), as modifications of `denso_cobotta_ros` |
| `openrosde_cobotta_launch`, `openrosde_cobotta_behaviors` (this repository)                   | [https://github.com/openrosde/openrosde-platform-cobotta](https://github.com/openrosde/openrosde-platform-cobotta)                            | [Apache-2.0](../../LICENSE) (Coarobo GK)                                                         |

> [!IMPORTANT]
> The patches are licensed under GPL-2.0-or-later, like the files of `denso_cobotta_ros` that they modify, rather than under the Apache License 2.0 of the rest of this repository.
