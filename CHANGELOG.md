# Changelog

All notable changes to this project are documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/2.0.0/), and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

## [4.0.0-beta.1] - 2026-12-31

Version 4 of the COBOTTA adds its simulation on ROS 2 beside ROS 1.
It goes with the core 4.0 of OpenRoSDE.
It is a beta, since this version has never run on a real COBOTTA, so keep a person beside the robot, with its emergency stop at hand, for its first motions.
On ROS 2 it is experimental, and has run in simulation only.

### Added

- The platform `cobotta-ros2` runs the COBOTTA on ROS 2 Lyrical in simulation, with Gazebo and MoveIt, from the packages that DENSO publishes, and stays experimental, since no real arm has run it (#4).

### Changed

- **Breaking:** The platform on ROS 1 is now `cobotta-ros1`, and its workspace moves from `ros/` to `ros1/` (#4).
  Migration: update the core and this repository together, then run `bash ./SWITCH-ROBOT-PLATFORM.bash cobotta-ros1`, while the core still accepts the old name `cobotta` with a warning.
- Every command that moves the real arm has a warning beside it, and `README.md` says what has run on real hardware so far (#4).

### Removed

- **Breaking:** The Terminator layouts are gone, since `RUN-TMUX-SESSION.bash` opens the same terminals (#4).

### Fixed

- On ROS 1, the bringup of the real arm loads its robot description, without which the driver stopped (#4).

## [3.1.0] - 2026-12-31

The first version of the COBOTTA in its own repository.
It goes with the core 3.1 of OpenRoSDE.
The bringup of the real arm stops for want of its robot description, which the next version corrects.

### Added

- The platform `cobotta` runs the DENSO COBOTTA on ROS 1 Noetic, with MoveIt and Gazebo.

[Unreleased]: https://github.com/openrosde/openrosde-platform-cobotta/compare/v4.0.0-beta.1...dev
[4.0.0-beta.1]: https://github.com/openrosde/openrosde-platform-cobotta/compare/v3.1.0...v4.0.0-beta.1
[3.1.0]: https://github.com/openrosde/openrosde-platform-cobotta/releases/tag/v3.1.0
