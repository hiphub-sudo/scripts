#!/bin/bash

if [ ! -d "$HOME/catkin_ws/src" ]; then
    mkdir -p ~/catkin_ws/src
    cd ~/catkin_ws/src
    catkin_init_workspace
    cd ~/catkin_ws
    catkin_make
    source devel/setup.bash
fi

cd ~/catkin_ws/src
catkin_create_pkg turtle_action rospy actionlib actionlib_msgs turtlesim geometry_msgs std_msgs
cd turtle_action

cat > package.xml << 'EOF'
<?xml version="1.0"?>
<package format="2">
  <n>turtle_action</n>
  <version>1.0.0</version>
  <description>Turtle action coordination package</description>
  <maintainer email="user@todo.todo">User</maintainer>
  <license>MIT</license>
  <buildtool_depend>catkin</buildtool_depend>
  <build_depend>rospy</build_depend>
  <build_depend>actionlib</build_depend>
  <build_depend>actionlib_msgs</build_depend>
  <build_depend>turtlesim</build_depend>
  <build_depend>geometry_msgs</build_depend>
  <build_depend>std_msgs</build_depend>
  <build_depend>message_generation</build_depend>
  <build_export_depend>rospy</build_export_depend>
  <build_export_depend>actionlib</build_export_depend>
  <build_export_depend>actionlib_msgs</build_export_depend>
  <build_export_depend>turtlesim</build_export_depend>
  <build_export_depend>geometry_msgs</build_export_depend>
  <build_export_depend>std_msgs</build_export_depend>
  <exec_depend>rospy</exec_depend>
  <exec_depend>actionlib</exec_depend>
  <exec_depend>actionlib_msgs</exec_depend>
  <exec_depend>turtlesim</exec_depend>
  <exec_depend>geometry_msgs</exec_depend>
  <exec_depend>std_msgs</exec_depend>
  <exec_depend>message_runtime</exec_depend>
</package>
EOF

cat > CMakeLists.txt << 'EOF'
cmake_minimum_required(VERSION 3.0.2)
project(turtle_action)
find_package(catkin REQUIRED COMPONENTS rospy actionlib actionlib_msgs turtlesim geometry_msgs std_msgs message_generation)
add_action_files(DIRECTORY action FILES TurtleMove.action)
generate_messages(DEPENDENCIES actionlib_msgs std_msgs)
catkin_package(CATKIN_DEPENDS rospy actionlib actionlib_msgs turtlesim geometry_msgs std_msgs message_runtime)
include_directories(${catkin_INCLUDE_DIRS})
catkin_install_python(PROGRAMS 
  scripts/turtle_action_server.py
  scripts/turtle_coordinator.py
  DESTINATION ${CATKIN_PACKAGE_BIN_DESTINATION})
install(DIRECTORY launch/ DESTINATION ${CATKIN_PACKAGE_SHARE_DESTINATION}/launch)
install(DIRECTORY action/ DESTINATION ${CATKIN_PACKAGE_SHARE_DESTINATION}/action)
EOF

mkdir -p action
cat > action/TurtleMove.action << 'EOF'
float32 distance
float32 turn_angle
---
bool success
float32 final_x
float32 final_y
---
float32 current_distance
EOF

mkdir -p scripts

cat > scripts/turtle_action_server.py << 'EOF'
#!/usr/bin/env python

import rospy
import actionlib
from turtle_action.msg import TurtleMoveAction, TurtleMoveFeedback, TurtleMoveResult
from geometry_msgs.msg import Twist
from turtlesim.msg import Pose
import math

class TurtleActionServer:
    def __init__(self, turtle_name):
        self.turtle_name = turtle_name
        self.current_pose = Pose()
        
        rospy.Subscriber('/{}/pose'.format(turtle_name), Pose, self.pose_callback)
        self.vel_pub = rospy.Publisher('/{}/cmd_vel'.format(turtle_name), Twist, queue_size=10)
        
        self.server = actionlib.SimpleActionServer(
            '/{}_move'.format(turtle_name),
            TurtleMoveAction,
            execute_cb=self.execute_cb,
            auto_start=False
        )
        self.server.start()
        rospy.loginfo("{} action server started".format(turtle_name))
    
    def pose_callback(self, msg):
        self.current_pose = msg
    
    def execute_cb(self, goal):
        rate = rospy.Rate(10)
        feedback = TurtleMoveFeedback()
        result = TurtleMoveResult()
        
        if goal.turn_angle != 0:
            self.turn(goal.turn_angle)
            rospy.sleep(0.5)
        
        if goal.distance > 0:
            start_x = self.current_pose.x
            start_y = self.current_pose.y
            
            twist = Twist()
            twist.linear.x = 1.0
            
            while not rospy.is_shutdown():
                distance_moved = math.sqrt(
                    (self.current_pose.x - start_x)**2 + 
                    (self.current_pose.y - start_y)**2
                )
                
                feedback.current_distance = distance_moved
                self.server.publish_feedback(feedback)
                
                if distance_moved >= goal.distance:
                    break
                
                self.vel_pub.publish(twist)
                rate.sleep()
            
            twist.linear.x = 0
            self.vel_pub.publish(twist)
        
        result.success = True
        result.final_x = self.current_pose.x
        result.final_y = self.current_pose.y
        self.server.set_succeeded(result)
        rospy.loginfo("{} completed: distance={:.2f}m".format(self.turtle_name, goal.distance))
    
    def turn(self, angle):
        twist = Twist()
        if angle > 0:
            twist.angular.z = 1.5
        else:
            twist.angular.z = -1.5
        
        duration = abs(angle) / abs(twist.angular.z)
        start_time = rospy.Time.now()
        
        rate = rospy.Rate(10)
        while (rospy.Time.now() - start_time).to_sec() < duration:
            self.vel_pub.publish(twist)
            rate.sleep()
        
        twist.angular.z = 0
        self.vel_pub.publish(twist)

if __name__ == '__main__':
    rospy.init_node('turtle_action_server')
    turtle_name = rospy.get_param('~turtle_name', 'turtle1')
    server = TurtleActionServer(turtle_name)
    rospy.spin()
EOF

cat > scripts/turtle_coordinator.py << 'EOF'
#!/usr/bin/env python

import rospy
import actionlib
from turtle_action.msg import TurtleMoveAction, TurtleMoveGoal

class TurtleCoordinator:
    def __init__(self):
        rospy.init_node('turtle_coordinator')
        
        self.t1_client = actionlib.SimpleActionClient('/t1_move', TurtleMoveAction)
        self.t2_client = actionlib.SimpleActionClient('/t2_move', TurtleMoveAction)
        self.t3_client = actionlib.SimpleActionClient('/t3_move', TurtleMoveAction)
        
        rospy.loginfo("Waiting for action servers...")
        self.t1_client.wait_for_server()
        self.t2_client.wait_for_server()
        self.t3_client.wait_for_server()
        rospy.loginfo("All servers connected!")
        
    def execute_sequence(self):
        rospy.loginfo("=== Starting Turtle Sequence ===")
        
        rospy.loginfo("Step 1: T1 moving forward 10cm (0.1m)")
        goal1 = TurtleMoveGoal()
        goal1.distance = 0.1
        goal1.turn_angle = 0
        self.t1_client.send_goal(goal1)
        self.t1_client.wait_for_result()
        result1 = self.t1_client.get_result()
        rospy.loginfo("T1 completed at ({:.2f}, {:.2f})".format(result1.final_x, result1.final_y))
        
        rospy.loginfo("Step 2: T3 turning right and moving 20cm (0.2m)")
        goal3 = TurtleMoveGoal()
        goal3.distance = 0.2
        goal3.turn_angle = -1.57
        self.t3_client.send_goal(goal3)
        self.t3_client.wait_for_result()
        result3 = self.t3_client.get_result()
        rospy.loginfo("T3 completed at ({:.2f}, {:.2f})".format(result3.final_x, result3.final_y))
        
        rospy.loginfo("Step 3: T2 turning left and moving 15cm (0.15m)")
        goal2 = TurtleMoveGoal()
        goal2.distance = 0.15
        goal2.turn_angle = 1.57
        self.t2_client.send_goal(goal2)
        self.t2_client.wait_for_result()
        result2 = self.t2_client.get_result()
        rospy.loginfo("T2 completed at ({:.2f}, {:.2f})".format(result2.final_x, result2.final_y))
        
        rospy.loginfo("=== Sequence Complete ===")

if __name__ == '__main__':
    try:
        coordinator = TurtleCoordinator()
        coordinator.execute_sequence()
    except rospy.ROSInterruptException:
        pass
EOF

chmod +x scripts/turtle_action_server.py
chmod +x scripts/turtle_coordinator.py

mkdir -p launch
cat > launch/turtle_action.launch << 'EOF'
<launch>
  <node name="turtlesim" pkg="turtlesim" type="turtlesim_node" output="screen"/>
  
  <node name="spawn_t2" pkg="turtlesim" type="turtle_teleport_absolute" 
        args="3.0 5.5 0 __name:=t2" output="screen"/>
  <node name="spawn_t3" pkg="turtlesim" type="turtle_teleport_absolute" 
        args="8.0 5.5 0 __name:=t3" output="screen"/>
  
  <node name="t1_action_server" pkg="turtle_action" type="turtle_action_server.py" output="screen">
    <param name="turtle_name" value="turtle1"/>
    <remap from="/turtle1" to="/t1"/>
  </node>
  
  <node name="t2_action_server" pkg="turtle_action" type="turtle_action_server.py" output="screen">
    <param name="turtle_name" value="t2"/>
  </node>
  
  <node name="t3_action_server" pkg="turtle_action" type="turtle_action_server.py" output="screen">
    <param name="turtle_name" value="t3"/>
  </node>
</launch>
EOF

cd ~/catkin_ws
catkin_make
source devel/setup.bash

echo ""
echo "To run:"
echo "1.roslaunch turtle_action turtle_action.launch"
echo "2.rosrun turtle_action turtle_coordinator.py"