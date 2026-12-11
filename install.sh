#!/usr/bin/env bash
set -e

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PX4_DIR="$HOME/PX4-Autopilot"
VENV_DIR="$HOME/px4_venv"

echo "=== 1. Installing base tools & Gazebo Harmonic ==="
sudo apt-get update
sudo apt-get install -y curl lsb-release gnupg git ccache python3-venv \
  libopencv-dev libgstreamer1.0-dev libgstreamer-plugins-base1.0-dev

if ! command -v gz &> /dev/null; then
  sudo curl -sSL https://packages.osrfoundation.org/gazebo.gpg \
    --output /usr/share/keyrings/pkgs-osrf-archive-keyring.gpg
  echo "deb [arch=$(dpkg --print-architecture) signed-by=/usr/share/keyrings/pkgs-osrf-archive-keyring.gpg] https://packages.osrfoundation.org/gazebo/ubuntu-stable noble main" \
    | sudo tee /etc/apt/sources.list.d/gazebo-stable.list > /dev/null
  sudo apt-get update
  sudo apt-get install -y gz-harmonic
fi

echo "=== 2. Cloning PX4-Autopilot at pinned commit ==="
if [ ! -d "$PX4_DIR" ]; then
  git clone https://github.com/PX4/PX4-Autopilot.git --recursive "$PX4_DIR"
fi

if [ -f "$REPO_DIR/PX4_COMMIT.txt" ]; then
  PINNED_COMMIT=$(cat "$REPO_DIR/PX4_COMMIT.txt")
  git -C "$PX4_DIR" fetch --all
  git -C "$PX4_DIR" checkout "$PINNED_COMMIT"
  git -C "$PX4_DIR" submodule update --init --recursive
fi

echo "=== 3. Installing PX4 core build dependencies ==="
bash "$PX4_DIR/Tools/setup/ubuntu.sh" --no-sim-tools --no-nuttx

echo "=== 4. Applying custom simulation overlay ==="
cp -r "$REPO_DIR/px4_overlay/"* "$PX4_DIR/"
touch "$PX4_DIR/ROMFS/px4fmu_common/init.d-posix/px4-rc.uxrce_dds"

echo "=== 5. Setting up Python virtual environment ==="
python3 -m venv "$VENV_DIR"
source "$VENV_DIR/bin/activate"
pip install --upgrade pip
pip install pymavlink
pip install -r "$PX4_DIR/Tools/setup/requirements.txt"

echo "=== Setup complete! ==="
echo "Activate the venv with: source $VENV_DIR/bin/activate"
echo "Run the sim with:       cd $PX4_DIR && make px4_sitl gz_davey_drones_baylands"
