#!/bin/sh
sudo systemctl enable --now serial-getty@ttyS0.service
sudo systemctl unmask serial-getty@ttyS0.service
sudo systemctl disable --now serial-getty@ttyS0.service
sudo systemctl mask serial-getty@ttyS0.service
echo 'Also make sure to change the console= line from  tty0/ttyS0  to  tty2/ttyS2  in /boot/extlinux/extlinux.conf !'

