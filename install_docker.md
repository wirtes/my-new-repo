# Installing Docker on Debian Bookworm


```
# install
sudo apt install -y ca-certificates curl gnupg lsb-release
sudo install -m 0755 -d /etc/apt/keyrings
curl -fsSL https://download.docker.com/linux/debian/gpg | sudo gpg --dearmor -o /etc/apt/keyrings/docker.gpg
echo "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.gpg] https://download.docker.com/linux/debian $(. /etc/os-release && echo "$VERSION_CODENAME") stable" | sudo tee /etc/apt/sources.list.d/docker.list > /dev/null
sudo apt update
sudo apt install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin

# enable on boot
sudo systemctl enable docker
sudo systemctl start docker
```



1️⃣ Uninstall any old Docker packages
sudo apt remove docker docker-engine docker.io containerd runc
This won’t remove images/containers, just the old binaries.
2️⃣ Install prerequisites
sudo apt update
sudo apt install -y ca-certificates curl gnupg lsb-release
3️⃣ Add Docker’s official GPG key and repo
sudo install -m 0755 -d /etc/apt/keyrings
curl -fsSL https://download.docker.com/linux/debian/gpg | sudo gpg --dearmor -o /etc/apt/keyrings/docker.gpg
sudo chmod a+r /etc/apt/keyrings/docker.gpg
Add the repo:
echo \
  "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.gpg] https://download.docker.com/linux/debian \
  $(. /etc/os-release && echo "$VERSION_CODENAME") stable" | \
  sudo tee /etc/apt/sources.list.d/docker.list > /dev/null
4️⃣ Install Docker Engine + CLI + Compose plugin
sudo apt update
sudo apt install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin
Check:
docker --version
5️⃣ Start Docker and enable it on boot
sudo systemctl enable docker
sudo systemctl start docker
Verify it’s active and will start automatically:
systemctl status docker
You should see Active: active (running) and enabled.
6️⃣ (Optional) Run Docker as your user without sudo
sudo usermod -aG docker $USER
Log out and back in (or newgrp docker) for the group change to take effect. Test:
docker run hello-world
