<p align="center">
  <a href="https://openrosde.org/">
    <img src="https://raw.githubusercontent.com/openrosde/.github/main/profile/assets/robots/cobotta.svg" alt="Silhouette of the COBOTTA" width="192" height="192">
  </a>
</p>

# OpenRoSDE Platform COBOTTA

The Denso COBOTTA platforms of [OpenRoSDE](https://github.com/openrosde/openrosde), read "Open Robotic SDE", the open-source Software Development Environment for collaborative robotics research maintained by [Coarobo GK](https://coarobo.com/): `cobotta-ros1` on ROS 1 Noetic, and `cobotta-ros2` on ROS 2 Lyrical beside it, in simulation.
It is an extension that OpenRoSDE finds by name once it is cloned into `extensions/openrosde-platform-cobotta/` of the core.

[![Test with OpenRoSDE](https://github.com/openrosde/openrosde-platform-cobotta/actions/workflows/test-with-openrosde.yml/badge.svg?branch=main)](https://github.com/openrosde/openrosde-platform-cobotta/actions/workflows/test-with-openrosde.yml)
[![ROS Noetic](https://img.shields.io/badge/ROS_Noetic-Framework-blue?logo=ros&logoColor=white)](http://wiki.ros.org/noetic)
[![ROS 2 Lyrical](https://img.shields.io/badge/ROS_2_Lyrical-Framework-blue?logo=ros&logoColor=white)](https://docs.ros.org/en/lyrical/)
[![Gazebo](https://img.shields.io/badge/Gazebo-Simulator-blue)](http://gazebosim.org/)
[![OpenRoSDE](https://img.shields.io/badge/OpenRoSDE-Platform-blue)](https://github.com/openrosde/openrosde)

[![License: Apache 2.0](https://img.shields.io/badge/License-Apache_2.0-green)](LICENSE)

## 🤖 Robot Platform

| Platform       | Robot                                                                                            | ROS           | Documentation                                                                |
| -------------- | ------------------------------------------------------------------------------------------------ | ------------- | ---------------------------------------------------------------------------- |
| `cobotta-ros1` | [Denso COBOTTA](https://www.denso-wave.com/en/robot/product/collaborative/cobotta.html)          | ROS 1 Noetic  | [docs/robot-platforms/cobotta-ros1.md](docs/robot-platforms/cobotta-ros1.md) |
| `cobotta-ros2` | [Denso COBOTTA](https://www.denso-wave.com/en/robot/product/collaborative/cobotta.html) on ROS 2 | ROS 2 Lyrical | [docs/robot-platforms/cobotta-ros2.md](docs/robot-platforms/cobotta-ros2.md) |

> [!WARNING]
> **On ROS 2, this platform is experimental: it has run in Gazebo only, and never on a real COBOTTA, since its maintainers have no access to the robot.**
> The current version for ROS 1 has not run on a real COBOTTA either, so keep a person beside the robot, with its emergency stop at hand, for its first motions with it.

## 🚀 Quick Start

1. Clone and set up the core of OpenRoSDE on the Ubuntu development machine, as its [Quick Start](https://github.com/openrosde/openrosde#-quick-start) describes:

    ```shell
    git clone https://github.com/openrosde/openrosde.git && cd openrosde/
    bash ./SETUP-DEVEL-MACHINE.bash
    ```

    Reboot the machine, or log out and in again, so that your account may use Docker, then go back into `openrosde/`.

2. Clone this platform into `extensions/` of the core:

    ```shell
    git clone https://github.com/openrosde/openrosde-platform-cobotta.git extensions/openrosde-platform-cobotta
    ```

3. Switch to the platform, `cobotta-ros1` on ROS 1 or `cobotta-ros2` on ROS 2, which also clones the Git submodules of every extension and applies their patches:

    ```shell
    bash ./SWITCH-ROBOT-PLATFORM.bash cobotta-ros1
    ```

4. Pull or build the Docker images, then run the container:

    ```shell
    bash ./BUILD-DOCKER-IMAGE.bash
    bash ./RUN-DOCKER-CONTAINER.bash
    ```

5. Inside the container, build the Catkin workspaces, or the colcon workspaces on ROS 2:

    ```shell
    openrosde-initialize-new-container
    ```

6. Exit the container (`Ctrl+d`) and open the `tmux` session of the platform:

    ```shell
    bash ./RUN-TMUX-SESSION.bash
    ```

The core needs no change to find the platform, since `bash ./SWITCH-ROBOT-PLATFORM.bash` lists every platform of the cloned extensions.
Update the platform with `git -C extensions/openrosde-platform-cobotta pull`, then `bash ./scripts/update-git-submodules.bash`.

## 📁 Directory Structure

| Path                                                   | Content                                                                                                                                                                                    |
| ------------------------------------------------------ | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ |
| `env/cobotta-ros1.env`                                 | Default setup of the platform, which `bash ./SWITCH-ROBOT-PLATFORM.bash cobotta-ros1` copies to `.env.custom` of the core.                                                                 |
| `docker/cobotta-ros1-devel/Dockerfile`                 | Platform image `cobotta-ros1-devel`, built on the image `openrosde-base-ros1` of the core.                                                                                                 |
| `docker/docker-compose-cobotta-ros1.yaml`              | Docker Compose overlay of the platform.                                                                                                                                                    |
| `ros1/cobotta_catkin_ws/`                              | Catkin workspace with `openrosde_cobotta_launch`, `openrosde_cobotta_behaviors`, and the Git submodule `denso_cobotta_ros`.                                                                |
| `tmux/cobotta-ros1.panes`                              | Panes of the `tmux` sessions of the platform.                                                                                                                                              |
| `patches/ros1/`                                        | Four patches of `denso_cobotta_ros`, licensed under GPL-2.0-or-later as modifications of its files.                                                                                        |
| `scripts/cobotta-ros1/`                                | Script that `RESTART-CHRONY-SERVICE.bash` of the core calls, which explains that the COBOTTA has no Chrony service to restart.                                                             |
| `docs/robot-platforms/cobotta-ros1.md`                 | Documentation of the platform.                                                                                                                                                             |
| `env/cobotta-ros2.env`                                 | Default setup of the platform on ROS 2, which sets `OPENROSDE_ROS_VERSION=2` and `OPENROSDE_ROS_DISTRO=lyrical`.                                                                           |
| `docker/cobotta-ros2-devel/Dockerfile`                 | Platform image `cobotta-ros2-devel`, built on the image `openrosde-base-ros2` of the core.                                                                                                 |
| `docker/docker-compose-cobotta-ros2.yaml`              | Docker Compose overlay of the platform on ROS 2.                                                                                                                                           |
| `ros2/cobotta_colcon_ws/`                              | Colcon workspace with `openrosde_cobotta_launch`, `openrosde_cobotta_behaviors`, and the Git submodule `denso_robot_ros2` of DENSO WAVE.                                                   |
| `patches/ros2/cobotta_colcon_ws/src/denso_robot_ros2/` | Patches that run the simulated arm in the Gazebo of ROS 2 Lyrical, add the named poses of ROS 1, and name each mesh by its package.                                                        |
| `tmux/cobotta-ros2.panes`                              | Panes of the `tmux` sessions of the platform on ROS 2.                                                                                                                                     |
| `ci/check-in-container.bash`                           | Checks that the CI runs with no network: `ci/check-ros1-bringups.bash` on ROS 1, and `ci/check-ros2-arm.bash` with `ci/check-ros2-arm.py` and `ci/cobotta_ros2_check.launch.xml` on ROS 2. |
| `ci/allowed-simulation-launches.txt`                   | Launch file of the simulation that the check may start, which the CI of the core reads.                                                                                                    |
| `docs/robot-platforms/cobotta-ros2.md`                 | Documentation of the platform on ROS 2.                                                                                                                                                    |
| `.github/workflows/test-with-openrosde.yml`            | Workflow that tests this platform with the core of OpenRoSDE, as [Continuous Integration](#-continuous-integration) describes.                                                             |
| `.gitmodules`                                          | Git submodules of the Catkin and colcon workspaces, which `bash ./scripts/update-git-submodules.bash` of the core clones.                                                                  |
| `LICENSE`                                              | Text of the Apache License 2.0.                                                                                                                                                            |
| `LICENSES/GPL-2.0-or-later.txt`                        | Text of the GNU General Public License, version 2, which covers the patches.                                                                                                               |
| `NOTICE`                                               | MIT notice of the earlier code and notices of third-party software.                                                                                                                        |

The layout is the one of the core, which the [Extensions](https://github.com/openrosde/openrosde/blob/dev/docs/extensions.md) guide of OpenRoSDE describes.

## 📖 Documentation

| Document                                                                                                   | Description                                                      |
| ---------------------------------------------------------------------------------------------------------- | ---------------------------------------------------------------- |
| [Robot Platforms / COBOTTA](docs/robot-platforms/cobotta-ros1.md)                                          | Denso COBOTTA configuration, simulation, and operation           |
| [Robot Platforms / COBOTTA on ROS 2](docs/robot-platforms/cobotta-ros2.md)                                 | Denso COBOTTA on ROS 2 Lyrical: packages, simulation, and CI     |
| [`openrosde_cobotta_launch`](ros1/cobotta_catkin_ws/src/openrosde_cobotta_launch/README.md)                | Launch files of the platform on ROS 1                            |
| [`openrosde_cobotta_behaviors`](ros1/cobotta_catkin_ws/src/openrosde_cobotta_behaviors/README.md)          | FlexBE behaviors of the platform on ROS 1                        |
| [`openrosde_cobotta_launch` on ROS 2](ros2/cobotta_colcon_ws/src/openrosde_cobotta_launch/README.md)       | Launch files of the platform on ROS 2                            |
| [`openrosde_cobotta_behaviors` on ROS 2](ros2/cobotta_colcon_ws/src/openrosde_cobotta_behaviors/README.md) | FlexBE behaviors of the platform on ROS 2                        |
| [ROS 2](https://github.com/openrosde/openrosde/blob/dev/docs/ros2.md)                                      | How OpenRoSDE runs a platform on ROS 2 beside those on ROS 1     |
| [Basic Usage](https://github.com/openrosde/openrosde/blob/dev/docs/basic-usage.md)                         | Full setup guide of the core of OpenRoSDE                        |
| [Extensions](https://github.com/openrosde/openrosde/blob/dev/docs/extensions.md)                           | How OpenRoSDE finds the files of a cloned extension and tests it |

## 🧪 Continuous Integration

`.github/workflows/test-with-openrosde.yml` runs on every push to `dev` or `main`, on every pull request, and by hand (`workflow_dispatch`).
It calls the reusable workflow `extension.yml` of the core, `openrosde/openrosde/.github/workflows/extension.yml@dev` with `core-ref: dev`, which publishes nothing:

- It checks out the core on `dev` and clones the public extensions that `ci/extensions.repos` of the core pins.
- It checks out the commit under test in place of the pinned clone of this platform, so that a pull request from a fork is tested too.
- It tests only the setups that activate this platform, `cobotta-ros1` and `cobotta-ros2`, and builds the image of each platform locally on the published images of the core.
- It builds the Catkin or colcon workspaces in that image, then checks every launch entry point of the panes and runs `ci/check-in-container.bash` of this platform in a container with no network.
- It also checks that no script of the CI can move a robot, and that the meshes of the workspaces convert into valid GLB files.

The CI of the core of OpenRoSDE tests this platform at the commit that `ci/extensions.repos` of the core pins: it builds or reuses the image `ghcr.io/openrosde/cobotta-ros1-devel`, builds the Catkin workspaces in it, and checks every launch entry point of the panes.
It publishes the image as `dev` or `main` from those branches of the core, and under the tag of each release of the core.
It does the same for `cobotta-ros2` with the image `cobotta-ros2-devel` on the base image of ROS 2, builds its colcon workspace, and runs `ci/check-in-container.bash`, which moves the arm in Gazebo, with no network.

## 🔗 External Resources

- OpenRoSDE: [https://github.com/openrosde/openrosde](https://github.com/openrosde/openrosde)
- OpenRoSDE website: [https://openrosde.org/](https://openrosde.org/)
- Coarobo GK: [https://coarobo.com/](https://coarobo.com/)
- Denso COBOTTA: [https://www.denso-wave.com/en/robot/product/collaborative/cobotta.html](https://www.denso-wave.com/en/robot/product/collaborative/cobotta.html)

## 🐛 Reporting Issues

Please report any issue of this platform using the GitHub issue tracker: [https://github.com/openrosde/openrosde-platform-cobotta/issues](https://github.com/openrosde/openrosde-platform-cobotta/issues).
Report any issue of the scripts, the images, or the CI of OpenRoSDE in the issue tracker of the core: [https://github.com/openrosde/openrosde/issues](https://github.com/openrosde/openrosde/issues).

## 🤝 Contributing

- This repository uses explicit commit messages following the [Conventional Commits](https://www.conventionalcommits.org/en/v1.0.0/) specification.
- Open pull requests into `dev`, where the workflow of [Continuous Integration](#-continuous-integration) tests them with the core.
- [`AGENTS.md`](AGENTS.md) holds the rules of this repository, for people and AI agents alike.
- This repository follows the conventions of the core, which [https://github.com/openrosde/openrosde/blob/dev/AGENTS.md](https://github.com/openrosde/openrosde/blob/dev/AGENTS.md) and [https://github.com/openrosde/openrosde/blob/dev/CONTRIBUTING.md](https://github.com/openrosde/openrosde/blob/dev/CONTRIBUTING.md) describe.
- The contributing guide of the organization applies to this repository, which has none of its own: [https://github.com/openrosde/.github/blob/main/CONTRIBUTING.md](https://github.com/openrosde/.github/blob/main/CONTRIBUTING.md).
- Report a security vulnerability privately, as the security policy of the organization describes: [https://github.com/openrosde/.github/blob/main/SECURITY.md](https://github.com/openrosde/.github/blob/main/SECURITY.md).

## 👥 Authors & Acknowledgment

OpenRoSDE is maintained by [Coarobo GK](https://coarobo.com/).
Its maintainers, authors, and contributors are listed in the README of the core: [https://github.com/openrosde/openrosde#-authors--acknowledgment](https://github.com/openrosde/openrosde#-authors--acknowledgment).

## 🕰️ History

The files of this platform come from the SDE, the predecessor of OpenRoSDE archived at [https://gitlab.com/coarobo/SDE](https://gitlab.com/coarobo/SDE), at commit [`041d164`](https://gitlab.com/coarobo/SDE/-/commit/041d164201db41ac35db5efd7889e6424a84deca) of `dev`, where their earlier history lives.

## ⚖️ License

```
Copyright 2019 Coarobo GK

Licensed under the Apache License, Version 2.0
```

See [`LICENSE`](LICENSE) for the license, and [`NOTICE`](NOTICE) for the MIT notice of the earlier code and the notices of third-party software.

## 📜 Third-Party Software

This repository holds no third-party code apart from the Git submodules that it pins, which it does not redistribute, and the patches that it applies to them.
The images `cobotta-ros1-devel` and `cobotta-ros2-devel` and the workspaces bring the third-party software below, each under its own license, as [`NOTICE`](NOTICE) records.

| Component                                                                              | Source                                                                                                                                                                                               | License                                                                                       |
| -------------------------------------------------------------------------------------- | ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | --------------------------------------------------------------------------------------------- |
| `denso_cobotta_ros`                                                                    | Git submodule from https://github.com/DENSORobot/denso_cobotta_ros, branch `melodic-devel`, commit `bb60e75`                                                                                         | [GPL-2.0-or-later](https://spdx.org/licenses/GPL-2.0-or-later.html) (DENSO WAVE INCORPORATED) |
| The four patches of `patches/ros1/cobotta_catkin_ws/src/denso_cobotta_ros/`            | This repository, as modifications of files of `denso_cobotta_ros`                                                                                                                                    | [GPL-2.0-or-later](LICENSES/GPL-2.0-or-later.txt)                                             |
| ROS Noetic, Gazebo, FlexBE, and the other packages of the image `openrosde-base-ros1`  | The core of OpenRoSDE, https://github.com/openrosde/openrosde                                                                                                                                        | Per upstream, such as BSD, Apache-2.0, or MIT                                                 |
| `denso_robot_ros2`                                                                     | Git submodule from https://github.com/DENSORobot/denso_robot_ros2, branch `humble`, commit `2805694`, whose packages `denso_robot_descriptions` and `denso_robot_moveit_config` the workspace builds | [Apache-2.0](https://spdx.org/licenses/Apache-2.0.html) (DENSO WAVE INCORPORATED)             |
| The three patches of `patches/ros2/cobotta_colcon_ws/src/denso_robot_ros2/`            | This repository, as modifications of files of `denso_robot_ros2`                                                                                                                                     | [Apache-2.0](LICENSE)                                                                         |
| ROS 2 Lyrical, Gazebo Jetty, and the other packages of the image `openrosde-base-ros2` | The core of OpenRoSDE, https://github.com/openrosde/openrosde                                                                                                                                        | Per upstream, such as BSD, Apache-2.0, or MIT                                                 |

> [!IMPORTANT]
> The driver `denso_cobotta_ros` is licensed under GPL-2.0-or-later, and so are the four patches of `patches/ros1/`, which modify its files.
> The rest of this repository is licensed under the Apache License 2.0.
