#!/bin/sh

# Install dependencies
sudo apt update
sudo apt install -y openssh-server screen htop mosquitto mosquitto-clients python3-pip python3-full rsync avahi-daemon dosfstools parted

# DEPRECATED: We now get temperatures over UART!
  # Dirty hack, but may be needed if python-lgpio is not available!
  # pip install rpi-lgpio

# Copy otgw files
sudo cp -Rpv ../otgw /opt/
sudo chown root:root -R /opt/otgw
sudo chmod +x /opt/otgw/scripts/*.py
sudo chmod +x /opt/otgw/scripts/*.sh

# Python runs in a virtual environment to avoid python package version issues
sudo python3 -m venv /opt/otgw/venv
sudo /opt/otgw/venv/bin/pip install --upgrade pip
sudo /opt/otgw/venv/bin/pip install paho-mqtt

# Allow access to ttyS0 for user otgw
echo 'ACTION=="add", SUBSYSTEM=="tty", KERNEL=="ttyS0", OWNER="otgw", GROUP="otgw", MODE="0666"' | sudo tee /etc/udev/rules.d/99-otgw.rules
sudo udevadm control --reload-rules
sudo udevadm trigger --subsystem-match=tty
sudo chmod 0666 /dev/ttyS0

# Disable getty on ttyS0 so we can read temps...
sudo systemctl enable --now serial-getty@ttyS0.service
sudo systemctl unmask serial-getty@ttyS0.service
sudo systemctl disable --now serial-getty@ttyS0.service
sudo systemctl mask serial-getty@ttyS0.service
echo 'Also make sure to change the console= line from  tty0/ttyS0  to  tty2/ttyS2  in /boot/extlinux/extlinux.conf !'

# Make sure /run/log does not fill up
sudo mkdir -p /etc/systemd/journald.conf.d
sudo tee /etc/systemd/journald.conf.d/limits.conf >/dev/null <<'EOF'
[Journal]
RuntimeMaxUse=8M
RuntimeKeepFree=16M
EOF

sudo systemctl restart systemd-journald
sudo journalctl --rotate
sudo journalctl --vacuum-size=8M

# Run first boot script (?)
# sudo bash /opt/otgw/first-boot.sh

