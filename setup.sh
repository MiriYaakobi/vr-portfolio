#!/usr/bin/env bash
# Vulnerability Research lab environment setup script.
# Run inside an isolated Linux VM (Kali or Ubuntu).
set -e

# Core tools: compiler toolchain, debugger, git, Python, Docker, and checksec
sudo apt update
sudo apt install -y build-essential gdb git python3 python3-pip python3-venv docker.io docker-compose-plugin checksec

# pwndbg: GDB plugin for exploit development, integrates well with pwntools
if [ ! -d pwndbg ]; then
  git clone https://github.com/pwndbg/pwndbg
  ( cd pwndbg && ./setup.sh )
fi

# Install pwntools inside a dedicated Python virtual environment
python3 -m venv ~/vr-venv
# To activate: source ~/vr-venv/bin/activate
~/vr-venv/bin/pip install pwntools

# Ghidra: requires Java 21 (available directly via apt on Kali)
sudo apt install -y ghidra || echo "If apt could not find ghidra, download it manually from the official NSA website."

# Add the current user to the docker group to run Docker without sudo (re-login required)
sudo usermod -aG docker "$USER"

echo "Setup complete. Activate the virtual environment with: source ~/vr-venv/bin/activate"