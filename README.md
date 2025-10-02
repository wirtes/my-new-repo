# Setup XFCE and VNC on Debian Bookworm

Prompt: create a single bash script for debian bookworm that installs xfce and then installs a vnc server so that the desktop can be accessed from another machine on the local network.

Awesome—here’s a single, copy-paste Bash script that installs XFCE and a TigerVNC server on Debian Bookworm, configures it to run on display :1 (port 5901), and makes it accessible from other machines on your local network.
Save as `setup-xfce-vnc.sh`, then run:
`chmod +x setup-xfce-vnc.sh && sudo ./setup-xfce-vnc.sh`

Notes
The script does not set localhost in the VNC config, so LAN clients can connect. If you later want to lock it down, add localhost to /etc/tigervnc/vncserver-config-defaults and use SSH tunneling.
It uses the current sudoing user ($SUDO_USER) for the desktop session and maps :1 → username in /etc/tigervnc/vncserver.users.
If you already had a broken vncserver@.service, this script ignores it and uses the correct tigervncserver@.service template Debian ships.

Install Firefox (needed to authenticate to GitHub): 
```
sudo apt update
sudo apt install firefox-esr
```

