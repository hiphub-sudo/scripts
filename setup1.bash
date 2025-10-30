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
catkin_create_pkg teleop_bot rospy geometry_msgs std_msgs
cd teleop_bot

cat > package.xml << 'EOF'
<?xml version="1.0"?>
<package format="2">
  <name>teleop_bot</name>
  <version>1.0.0</version>
  <description>Teleoperation package for robot control</description>
  <maintainer email="user@todo.todo">User</maintainer>
  <license>MIT</license>
  <buildtool_depend>catkin</buildtool_depend>
  <build_depend>rospy</build_depend>
  <build_depend>geometry_msgs</build_depend>
  <build_depend>std_msgs</build_depend>
  <build_export_depend>rospy</build_export_depend>
  <build_export_depend>geometry_msgs</build_export_depend>
  <build_export_depend>std_msgs</build_export_depend>
  <exec_depend>rospy</exec_depend>
  <exec_depend>geometry_msgs</exec_depend>
  <exec_depend>std_msgs</exec_depend>
</package>
EOF

cat > CMakeLists.txt << 'EOF'
cmake_minimum_required(VERSION 3.0.2)
project(teleop_bot)
find_package(catkin REQUIRED COMPONENTS rospy geometry_msgs std_msgs)
catkin_package(CATKIN_DEPENDS rospy geometry_msgs std_msgs)
include_directories(${catkin_INCLUDE_DIRS})
catkin_install_python(PROGRAMS scripts/teleop_node.py DESTINATION ${CATKIN_PACKAGE_BIN_DESTINATION})
install(DIRECTORY launch/ DESTINATION ${CATKIN_PACKAGE_SHARE_DESTINATION}/launch)
EOF

mkdir -p scripts
cat > scripts/teleop_node.py << 'EOF'
#!/usr/bin/env python

import rospy
from geometry_msgs.msg import Twist
import sys
import termios
import tty
import select

class TeleopBot:
    def __init__(self):
        rospy.init_node('teleop_bot', anonymous=True)
        self.vel_pub = rospy.Publisher('/cmd_vel', Twist, queue_size=10)
        self.max_linear_speed = 0.6
        self.max_angular_speed = 1.0
        self.linear_speed = 0.0
        self.angular_speed = 0.0
        self.linear_increment = 0.1
        self.angular_increment = 0.2
        self.settings = termios.tcgetattr(sys.stdin)
        self.print_instructions()
    
    def print_instructions(self):
        print("\nTELEOP BOT CONTROLLER")
        print("1: Forward/Backward (0-0.6 m/s) | Arrows: Left/Right (0-1 rad/s) | SPACE: Halt | Q: Quit\n")
        self.print_status()
    
    def print_status(self):
        print("\rLinear: {:.2f} m/s | Angular: {:.2f} rad/s".format(self.linear_speed, self.angular_speed), end='')
        sys.stdout.flush()
    
    def get_key(self):
        tty.setraw(sys.stdin.fileno())
        rlist, _, _ = select.select([sys.stdin], [], [], 0.1)
        if rlist:
            key = sys.stdin.read(1)
            if key == '\x1b':
                key += sys.stdin.read(2)
        else:
            key = ''
        termios.tcsetattr(sys.stdin, termios.TCSADRAIN, self.settings)
        return key
    
    def constrain(self, value, min_val, max_val):
        return max(min_val, min(max_val, value))
    
    def halt(self):
        self.linear_speed = 0.0
        self.angular_speed = 0.0
        self.publish_velocity()
    
    def publish_velocity(self):
        twist = Twist()
        twist.linear.x = self.linear_speed
        twist.angular.z = self.angular_speed
        self.vel_pub.publish(twist)
    
    def run(self):
        rate = rospy.Rate(10)
        try:
            while not rospy.is_shutdown():
                key = self.get_key()
                if key == 'q' or key == 'Q':
                    self.halt()
                    break
                elif key == '1':
                    self.linear_speed += self.linear_increment
                    self.linear_speed = self.constrain(self.linear_speed, -self.max_linear_speed, self.max_linear_speed)
                elif key == '!':
                    self.linear_speed -= self.linear_increment
                    self.linear_speed = self.constrain(self.linear_speed, -self.max_linear_speed, self.max_linear_speed)
                elif key == '\x1b[D':
                    self.angular_speed += self.angular_increment
                    self.angular_speed = self.constrain(self.angular_speed, -self.max_angular_speed, self.max_angular_speed)
                elif key == '\x1b[C':
                    self.angular_speed -= self.angular_increment
                    self.angular_speed = self.constrain(self.angular_speed, -self.max_angular_speed, self.max_angular_speed)
                elif key == ' ':
                    self.halt()
                self.publish_velocity()
                self.print_status()
                rate.sleep()
        except Exception as e:
            print("\nError:", e)
        finally:
            termios.tcsetattr(sys.stdin, termios.TCSADRAIN, self.settings)
            self.halt()

if __name__ == '__main__':
    try:
        teleop = TeleopBot()
        teleop.run()
    except rospy.ROSInterruptException:
        pass
EOF

chmod +x scripts/teleop_node.py

mkdir -p launch
cat > launch/teleop.launch << 'EOF'
<launch>
  <node name="teleop_bot" pkg="teleop_bot" type="teleop_node.py" output="screen"/>
</launch>
EOF

cd ~/catkin_ws
catkin_make
source devel/setup.bash

echo "Package created. Run with: roslaunch teleop_bot teleop.launch"