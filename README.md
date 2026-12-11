# Davey Drones PX4 + Gazebo Harmonic Simulation

Custom 7.5 kg (6.5 kg airframe + 1.0 kg detachable payload) quadcopter simulation in PX4 SITL and Gazebo Harmonic (v8.15), featuring a downward-facing L16 thermal camera and an RC-triggered payload drop.

## Recommended Environment
- **OS:** Native Ubuntu 24.04 (`noble`) or Linux Mint 22 (`wilma` using the `noble` Gazebo repo).
- **Note on WSL2:** Avoid WSL2 for QGroundControl + MAVLink forwarding due to Windows-to-WSL UDP packet drops.

## Quickstart Installation
```bash
git clone <YOUR_REPO_URL>
cd davey-drones-sim
./install.sh

## Architecture
- **Flight & Physics:** PX4 SITL + Gazebo Harmonic (baylands.sdf with a 350 K thermal target at 150 0 50).
- **Thermal Camera:** 256x192 L16 thermal sensor mounted on base_link, viewable in Gazebo's Image Display plugin on /thermal_camera/image.
- **Payload Drop:** Uses Gazebo's DetachableJoint (/magnet/release). Because Gazebo Harmonic does not natively map RC PWM to DetachableJoint, scripts/rc_bridge.py listens to QGroundControl's forwarded MAVLink stream on 127.0.0.1:14551 and triggers /magnet/release when Channel 5 goes high (>1500 PWM).
