# openrosde_cobotta_behaviors

The `openrosde_cobotta_behaviors` directory contains the FlexBE behavior package for the Denso COBOTTA platform on ROS 2.

- Maintainer: Lotfi El Hafi ([lotfi@coarobo.com](mailto:lotfi@coarobo.com)).
- Author: Lotfi El Hafi ([lotfi@coarobo.com](mailto:lotfi@coarobo.com)).

## Usage

Start the FlexBE behavior engine and WebUI:

```shell
ros2 launch openrosde_launch flexbe_webui_default.launch.xml
```

The behavior moves the arm with MoveIt, so start the bringup and MoveIt first.

## Behaviors

| Behavior | Description |
| --- | --- |
| `COBOTTA Example Behavior` | Example looping dance of the arm between the poses `home` and `up` of its SRDF |

## External Resources

- FlexBE Behavior Engine: [https://github.com/FlexBE/flexbe_behavior_engine](https://github.com/FlexBE/flexbe_behavior_engine)
- FlexBE WebUI: [https://github.com/FlexBE/flexbe_webui](https://github.com/FlexBE/flexbe_webui)
