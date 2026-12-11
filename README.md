# Davey Drones PX4 + Gazebo Harmonic Simulation

Custom 7.5 kg (6.5 kg airframe + 1.0 kg detachable payload) quadcopter simulation in PX4 SITL and Gazebo Harmonic (v8.15), featuring a downward-facing L16 thermal camera and an RC-triggered payload drop.

## Recommended Environment
- **OS:** Native Ubuntu 24.04 (`noble`), Windows using WSL 2 -> Ubuntu 24.04
- **Note on WSL2:** I had issues with WSL2. QGroundControl + MAVLink forwarding was not working well, possibly due to Windows-to-WSL UDP packet drops.

## Quickstart Installation
```bash
git clone https://github.com/LowFatBacon/davey-drones-sim
cd davey-drones-sim
./install.sh
```

## Architecture
- **Flight & Physics:** PX4 SITL + Gazebo Harmonic (baylands.sdf with a 350 K thermal target at 150 0 50).
- **Thermal Camera:** 256x192 L16 thermal sensor mounted on base_link, viewable in Gazebo's Image Display plugin on /thermal_camera/image.
- **Payload Drop:** Uses Gazebo's DetachableJoint (/magnet/release). Because Gazebo Harmonic does not natively map RC PWM to DetachableJoint, scripts/rc_bridge.py listens to QGroundControl's forwarded MAVLink stream on 127.0.0.1:14551 and triggers /magnet/release when Channel 5 goes high (>1500 PWM).

## How To Run
### QGroundControl Comm Link Setup
- **Native Linux (Recommended):** No manual Comm Link is required. Ensure **UDP** is checked under **Application Settings → General → AutoConnect to the following devices**; QGC will automatically connect to PX4 SITL on `127.0.0.1:14550`.
- **Windows + WSL2 (Works but difficult to add features using the RC switches):** If running PX4 inside WSL2 and QGC on Windows, you must create a manual UDP Comm Link:
  1. In your WSL2 terminal, run `hostname -I` to get your current WSL2 IP address (e.g., `172.x.x.x`).
  2. In QGC, go to **Application Settings → Comm Links → Add**.
  3. Set **Type** to `UDP`, **Port** to `0`, and add two **Server Addresses**:
     - `<YOUR_WSL_IP>:14550`
     - `<YOUR_WSL_IP>:18570`
  4. *(Note: WSL2 reassigns this IP on reboot, so you will need to update the link if it stops connecting.)*
### 2. Start PX4 + Gazebo:
Open a terminal window (WSL Ubuntu 24.04 if using Windows)
```Bash
cd ~/PX4-Autopilot
make px4_sitl gz_davey_drones_baylands
```

QGroundControl should report "connected"
### Payload drop:
In a new terminal:
```Bash
$ gz topic -t "/magnet/release" -m gz.msgs.Empty -p " "
```

## WIP Payload Drop: 
### 1. Start Payload Bridge (not currently working in Windows, untested in Linux)
```Bash
source ~/px4_venv/bin/activate
python3 ~/davey-drones-sim/scripts/rc_bridge.py
```
### 2. Configure QGroundControl: (not currently working in Windows, untested in Linux)
   - Application settings -> Telemetry -> MAVLink Forwarding
   - (LINUX) Set Host name = 127.0.0.1:14551
   - (Windows WSL) Find host name in WSL terminal
  ```Bash
  hostname -I
  ```
  - Set host name to "copied-wsl-ip":14551
  - Toggle Enable to ON

## Tested Versions
| Component | Version / Pin |
| :--- | :--- |
| **OS** | Ubuntu 24.04 (`noble`) / Linux Mint 22 (`wilma` via `noble` repo) |
| **PX4-Autopilot** | Commit `2a3719006f` (pinned in `PX4_COMMIT.txt`) |
| **Gazebo Harmonic** | `8.15.0` (`gz-harmonic`) |
| **pymavlink** | `2.4.50` *(used for `rc_bridge.py`; RC payload drop still WIP)* |
| **QGroundControl** | `<your QGC version>` |

# Known issues and suggestions for future work
## High Priority
- Using Windows WSL the RC switches are not read by Gazebo. Functions such as arm/disarm and payload release do not work via RC and must be done in QGroundControl or terminal.
- Add battery life feature. The sim currently does not reflect the battery life of the real drone.

## Low Priority
- Fix drone geometry/collision box. The payload attaches to the bottom of the drone box, not actually inside the payload region between the legs. This is because we're using a simple box for collisions rather than the true geometry of the drone. 
- Color the 3D model of the drone to improve visual
