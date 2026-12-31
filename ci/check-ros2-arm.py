#!/usr/bin/env python3

"""Check the COBOTTA on ROS 2, as 'ci/check-ros2-arm.bash' starts it, in Gazebo with no network.

It checks, with a timeout:
- that the controller manager runs the controllers of the arm,
- that the robot description names each mesh by its package, since 'rosbridge' serves no other file,
- that MoveIt plans and executes motions of the arm through the action '/move_group', to the named poses of the SRDF.

Usage: check-ros2-arm.py [--timeout <seconds>]
"""

import argparse
import os
import subprocess
import sys
import time
import xml.etree.ElementTree as ElementTree

import rclpy
from ament_index_python.packages import get_package_share_directory
from controller_manager_msgs.msg import ControllerManagerActivity
from moveit_msgs.action import MoveGroup
from moveit_msgs.msg import Constraints
from moveit_msgs.msg import JointConstraint
from moveit_msgs.msg import MoveItErrorCodes
from rclpy.action import ActionClient
from rclpy.parameter import Parameter
from rclpy.qos import DurabilityPolicy
from rclpy.qos import QoSProfile
from sensor_msgs.msg import JointState
from std_msgs.msg import String

CONTROLLERS = {
    "denso_joint_state_broadcaster",
    "denso_joint_trajectory_controller",
}

# Named poses of the SRDF, in the order of the motions.
POSES = ("home", "up", "home")

# Largest error of a joint after a motion, in radians.
JOINT_TOLERANCE = 0.05


class RobotCheck:
    def __init__(self, timeout):
        self.timeout = timeout
        self.node = rclpy.create_node("cobotta_ros2_check", parameter_overrides=[Parameter("use_sim_time", value=True)])
        self.joints = {}
        self.node.create_subscription(JointState, "/joint_states", lambda message: self.joints.update(zip(message.name, message.position)), 10)
        # The controllers are read from this topic, since every client of the service '/controller_manager/list_controllers' receives the answers to all of them, and a flood of answers pushes those of the spawners out of their queues.
        self.active_controllers = set()
        self.node.create_subscription(ControllerManagerActivity, "/controller_manager/activity", self.read_activity, QoSProfile(depth=1, durability=DurabilityPolicy.TRANSIENT_LOCAL))
        self.description = None
        self.node.create_subscription(String, "/robot_description", lambda message: setattr(self, "description", message.data), QoSProfile(depth=1, durability=DurabilityPolicy.TRANSIENT_LOCAL))
        self.move_group = ActionClient(self.node, MoveGroup, "/move_group")

    def wait_for(self, condition, what):
        end = time.monotonic() + self.timeout
        while not condition():
            if time.monotonic() > end:
                raise RuntimeError(f"Waited {self.timeout} s in vain for {what}.")
            rclpy.spin_once(self.node, timeout_sec=0.1)

    def wait_for_result(self, future, what):
        self.wait_for(future.done, what)
        return future.result()

    def read_activity(self, message):
        self.active_controllers = {controller.name for controller in message.controllers if controller.state.label == "active"}

    def check_controllers(self):
        self.wait_for(lambda: CONTROLLERS <= self.active_controllers, "the controllers " + ", ".join(sorted(CONTROLLERS)))
        print("Every controller of the arm runs.")

    def check_meshes(self):
        self.wait_for(lambda: self.description, "the robot description")
        meshes = [mesh.get("filename") for mesh in ElementTree.fromstring(self.description).iter("mesh")]
        others = [mesh for mesh in meshes if not mesh.startswith("package://")]
        if not meshes or others:
            raise RuntimeError(f"The robot description names {len(others)} of its {len(meshes)} meshes without a package, such as '{others[0] if others else ''}'.")
        print(f"The robot description names each of its {len(meshes)} meshes by its package.")

    def move_to(self, pose):
        srdf = os.path.join(get_package_share_directory("denso_robot_moveit_config"), "srdf", "denso_robot.srdf.xacro")
        robot = ElementTree.fromstring(subprocess.run(["xacro", srdf, "model:=cobotta"], check=True, capture_output=True, text=True).stdout)
        states = [state for state in robot.iter("group_state") if state.get("name") == pose]
        target = {joint.get("name"): float(joint.get("value")) for joint in states[0].iter("joint")}
        goal = MoveGroup.Goal()
        goal.request.group_name = "arm"
        goal.request.allowed_planning_time = 10.0
        start = self.node.get_clock().now()
        goal.request.num_planning_attempts = 5
        goal.request.max_velocity_scaling_factor = 1.0
        goal.request.max_acceleration_scaling_factor = 1.0
        constraints = [JointConstraint(joint_name=name, position=position, tolerance_above=0.01, tolerance_below=0.01, weight=1.0) for name, position in target.items()]
        goal.request.goal_constraints = [Constraints(joint_constraints=constraints)]
        self.wait_for(self.move_group.server_is_ready, "the action '/move_group'")
        handle = self.wait_for_result(self.move_group.send_goal_async(goal), f"the answer to the goal '{pose}'")
        if not handle.accepted:
            raise RuntimeError(f"MoveIt refused the goal '{pose}'.")
        code = self.wait_for_result(handle.get_result_async(), f"the end of the motion to '{pose}'").result.error_code.val
        if code != MoveItErrorCodes.SUCCESS:
            raise RuntimeError(f"The motion to '{pose}' failed with the MoveIt error code {code}.")
        self.wait_for(lambda: all(abs(self.joints.get(name, 1e9) - position) < JOINT_TOLERANCE for name, position in target.items()), f"the joints to reach '{pose}'")
        seconds = (self.node.get_clock().now() - start).nanoseconds / 1e9
        print(f"The arm reached '{pose}' after {seconds:.0f} s of the simulation, planning included.")


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--timeout", type=float, default=120.0)
    arguments = parser.parse_args()
    rclpy.init()
    check = RobotCheck(arguments.timeout)
    try:
        check.check_controllers()
        check.check_meshes()
        for pose in POSES:
            check.move_to(pose)
    except RuntimeError as error:
        print(f"Error: {error}")
        return 1
    print("The COBOTTA runs on ROS 2 with its controllers and MoveIt.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
