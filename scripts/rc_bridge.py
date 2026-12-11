import os
from pymavlink import mavutil

# Bind to port 14551 to catch QGC's forwarded stream
master = mavutil.mavlink_connection('udpin:0.0.0.0:14551')
print("Waiting for QGC MAVLink stream...")
master.wait_heartbeat()
print("Connected! Network is successfully bridged.")

# Force the flight controller to stream RC data at 10Hz
master.mav.command_long_send(
    master.target_system, master.target_component,
    mavutil.mavlink.MAV_CMD_SET_MESSAGE_INTERVAL, 0,
    65, 100000, 0, 0, 0, 0, 0)

print("Listening for all radio and joystick formats...")
payload_dropped = False

while True:
    # Listen for all 3 ways radio data can be transmitted
    msg = master.recv_match(type=['RC_CHANNELS', 'RC_CHANNELS_OVERRIDE', 'MANUAL_CONTROL'], blocking=True, timeout=0.5)
    
    if not msg:
        continue

    is_switch_high = False
    msg_type = msg.get_type()

    # Check standard radio formats (Channel 5 goes above 1500 PWM)
    if msg_type in ['RC_CHANNELS', 'RC_CHANNELS_OVERRIDE']:
        if msg.chan5_raw > 1500:
            is_switch_high = True
            
    # Check QGC joystick format (Buttons bitmask > 0)
    elif msg_type == 'MANUAL_CONTROL':
        if msg.buttons > 0:
            is_switch_high = True

    # Execute the drop logic
    if is_switch_high and not payload_dropped:
        print(f"[{msg_type}] Switch triggered! Dropping payload...")
        os.system('gz topic -t "/magnet/release" -m gz.msgs.Empty -p " "')
        payload_dropped = True
        
    elif not is_switch_high and payload_dropped:
        print(f"[{msg_type}] Switch reset. Ready for next flight.")
        payload_dropped = False