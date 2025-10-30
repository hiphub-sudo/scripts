
#!/bin/bash

cat << 'EOF'
╔══════════════════════════════════════════════════════════════╗
║           ROS MONITORING & VISUALIZATION COMMANDS            ║
╚══════════════════════════════════════════════════════════════╝

═══════════════════════════════════════════════════════════════
QUESTION 1: TELEOP BOT MONITORING
═══════════════════════════════════════════════════════════════

1. VIEW ALL ACTIVE NODES
   $ rosnode list
   Expected output:
     /rosout
     /teleop_bot

2. GET NODE INFORMATION
   $ rosnode info /teleop_bot
   Shows: publishers, subscribers, connections

3. VIEW ALL TOPICS
   $ rostopic list
   Expected output:
     /cmd_vel
     /rosout
     /rosout_agg

4. MONITOR VELOCITY COMMANDS (Real-time)
   $ rostopic echo /cmd_vel
   Shows linear and angular velocities as you control

5. CHECK VELOCITY PUBLISHING RATE
   $ rostopic hz /cmd_vel
   Shows how fast commands are being published

6. VIEW TOPIC INFORMATION
   $ rostopic info /cmd_vel
   Shows type, publishers, subscribers

7. VIEW COMPUTATION GRAPH (Visual)
   $ rqt_graph
   Opens GUI showing nodes and topics connections

8. VIEW ALL ROS LOGS
   $ rqt_console
   Shows all log messages from nodes


═══════════════════════════════════════════════════════════════
QUESTION 2: TURTLE ACTION MONITORING
═══════════════════════════════════════════════════════════════

1. VIEW TURTLESIM WINDOW
   Automatically opens when you run:
   $ roslaunch turtle_action turtle_action.launch
   OR
   $ roslaunch turtle_action simple_turtle.launch

2. VIEW ALL ACTIVE NODES
   $ rosnode list
   Expected output:
     /rosout
     /turtlesim
     /t1_action_server (if using actions)
     /t2_action_server (if using actions)
     /t3_action_server (if using actions)
     /turtle_coordinator (when running)

3. VIEW ALL TOPICS
   $ rostopic list
   Expected output:
     /rosout
     /rosout_agg
     /turtle1/cmd_vel
     /turtle1/color_sensor
     /turtle1/pose
     /t2/cmd_vel
     /t2/color_sensor
     /t2/pose
     /t3/cmd_vel
     /t3/color_sensor
     /t3/pose

4. MONITOR TURTLE POSITIONS (Real-time)
   $ rostopic echo /turtle1/pose
   $ rostopic echo /t2/pose
   $ rostopic echo /t3/pose

5. MONITOR TURTLE MOVEMENTS
   $ rostopic echo /turtle1/cmd_vel
   $ rostopic echo /t2/cmd_vel
   $ rostopic echo /t3/cmd_vel

6. VIEW ACTION SERVERS (if using actions)
   $ rostopic list | grep -i action
   Shows all action-related topics

7. VIEW COMPUTATION GRAPH
   $ rqt_graph
   Shows all nodes, topics, and connections visually

8. VIEW NODE DETAILS
   $ rosnode info /turtlesim
   $ rosnode info /t1_action_server
   $ rosnode info /turtle_coordinator

9. KILL SPECIFIC TURTLE NODE (if needed)
   $ rosnode kill /turtlesim

10. VIEW RQT MULTIPLOT (for plotting data)
    $ rqt_plot /turtle1/pose/x /turtle1/pose/y


═══════════════════════════════════════════════════════════════
COMPLETE TESTING WORKFLOW
═══════════════════════════════════════════════════════════════

FOR QUESTION 1 (TELEOP):
----------------------
Terminal 1:
$ roslaunch teleop_bot teleop.launch

Terminal 2 (Monitor velocity):
$ rostopic echo /cmd_vel

Terminal 3 (View graph):
$ rqt_graph

Terminal 4 (Check nodes):
$ rosnode list
$ rosnode info /teleop_bot


FOR QUESTION 2 (TURTLES - with Actions):
-----------------------------------------
Terminal 1:
$ roslaunch turtle_action turtle_action.launch
(Turtlesim window opens automatically)

Terminal 2 (Run coordinator):
$ rosrun turtle_action turtle_coordinator.py

Terminal 3 (Monitor T1 position):
$ rostopic echo /turtle1/pose

Terminal 4 (View graph):
$ rqt_graph

Terminal 5 (List all):
$ rosnode list
$ rostopic list


FOR QUESTION 2 (TURTLES - Simple Method):
------------------------------------------
Terminal 1:
$ roslaunch turtle_action simple_turtle.launch
(Turtlesim window opens automatically)

Terminal 2:
$ rosrun turtle_action simple_coordinator.py

Terminal 3 (Monitor all turtles):
$ rostopic echo /turtle1/pose &
$ rostopic echo /t2/pose &
$ rostopic echo /t3/pose &

Terminal 4 (View graph):
$ rqt_graph


═══════════════════════════════════════════════════════════════
USEFUL DEBUGGING COMMANDS
═══════════════════════════════════════════════════════════════

1. CHECK IF ROSCORE IS RUNNING
   $ rosnode list
   If error: start roscore first

2. VIEW ALL PARAMETERS
   $ rosparam list

3. RECORD BAG FILE (for playback)
   $ rosbag record -a
   Records all topics

4. PLAY BACK RECORDED DATA
   $ rosbag play <filename>.bag

5. CHECK ROS ENVIRONMENT
   $ echo $ROS_MASTER_URI
   $ echo $ROS_PACKAGE_PATH

6. FIND PACKAGE PATH
   $ rospack find teleop_bot
   $ rospack find turtle_action

7. VIEW PACKAGE DEPENDENCIES
   $ rospack depends teleop_bot
   $ rospack depends turtle_action

8. CLEAN BUILD
   $ cd ~/catkin_ws
   $ catkin_make clean
   $ catkin_make

9. SOURCE WORKSPACE (if commands not found)
   $ source ~/catkin_ws/devel/setup.bash
   Add to ~/.bashrc for persistence


═══════════════════════════════════════════════════════════════
GRAPHICAL TOOLS
═══════════════════════════════════════════════════════════════

1. RQT (Main GUI)
   $ rqt
   All-in-one GUI with plugins

2. RVIZ (3D Visualization)
   $ rviz
   For robot models and sensor data

3. RQT_GRAPH (Node/Topic Graph)
   $ rqt_graph
   Visual connection diagram

4. RQT_PLOT (Real-time Plotting)
   $ rqt_plot /turtle1/pose/x:y
   Plots turtle path

5. RQT_CONSOLE (Log Viewer)
   $ rqt_console
   All log messages

6. RQT_BAG (Bag File Player)
   $ rqt_bag
   GUI for bag files


═══════════════════════════════════════════════════════════════
EXPECTED OUTPUTS
═══════════════════════════════════════════════════════════════

QUESTION 1 - rostopic echo /cmd_vel:
---
linear:
  x: 0.3
  y: 0.0
  z: 0.0
angular:
  x: 0.0
  y: 0.0
  z: 0.4
---

QUESTION 2 - rostopic echo /turtle1/pose:
---
x: 5.544445
y: 5.544445
theta: 0.0
linear_velocity: 1.0
angular_velocity: 0.0
---

QUESTION 2 - rosnode list (with actions):
/rosout
/turtlesim
/t1_action_server
/t2_action_server
/t3_action_server
/turtle_coordinator

═══════════════════════════════════════════════════════════════
EOF