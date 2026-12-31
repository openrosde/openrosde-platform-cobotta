# openrosde_cobotta_launch

The `openrosde_cobotta_launch` package provides the launch files of the Denso COBOTTA platform on ROS 2, `cobotta-ros2`, beside the package of the same name in `ros1/cobotta_catkin_ws/` for the platform on ROS 1.

- Maintainer: Lotfi El Hafi ([lotfi@coarobo.com](mailto:lotfi@coarobo.com)).
- Author: Lotfi El Hafi ([lotfi@coarobo.com](mailto:lotfi@coarobo.com)).

## Gazebo Simulation

Recommended startup order:

```shell
ros2 launch openrosde_cobotta_launch cobotta_bringup_default_gazebo.launch.xml
ros2 launch openrosde_cobotta_launch cobotta_moveit_default_gazebo.launch.xml
ros2 launch openrosde_cobotta_launch cobotta_rviz_default.launch.xml
```

To start the same Gazebo stack in the `tmux` session of the platform:

```shell
bash ./RUN-TMUX-SESSION.bash "${USER}" default-gazebo
```

## Real Robot

No launch file of this package starts the real robot, as the [guide of the platform](../../../../docs/robot-platforms/cobotta-ros2.md#-real-robot) explains.

## Launch Files

| Launch File                                 | Description                                                             |
| ------------------------------------------- | ----------------------------------------------------------------------- |
| `cobotta_bringup_default_gazebo.launch.xml` | Denso COBOTTA Gazebo simulation, with `gui:=false` for the server alone |
| `cobotta_moveit_default_gazebo.launch.xml`  | MoveIt motion planning in the simulation                                |
| `cobotta_rviz_default.launch.xml`           | RViz visualization                                                      |
