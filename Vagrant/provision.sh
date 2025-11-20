#!/bin/sh
HOSTNAME=$(hostname)

apt update && apt install -y ca-certificates curl
install -m 777 -d /etc/apt/keyrings
curl -fsSL https://download.docker.com/linux/ubuntu/gpg -o /etc/apt/keyrings/docker.asc
chmod a+r /etc/apt/keyrings/docker.asc
echo \
  "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.asc] https://download.docker.com/linux/ubuntu \
  $(. /etc/os-release && echo "${UBUNTU_CODENAME:-$VERSION_CODENAME}") stable" | \
  tee /etc/apt/sources.list.d/docker.list > /dev/null
apt-get update


apt install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin
if [ "$HOSTNAME" = 'manager01' ]; then
    docker swarm init --advertise-addr 10.100.0.10
    TCKN=$(docker swarm join-token -q worker 2>/dev/null)
    echo $TCKN > /shared/1.txt
elif [ "$HOSTNAME" = 'worker01' ]; then
    sleep 30
    docker swarm join --token $(cat /shared/1.txt) 10.100.0.10:2377
elif [ "$HOSTNAME" = 'worker02' ]; then
    sleep 30
    docker swarm join --token $(cat /shared/1.txt) 10.100.0.10:2377
fi


