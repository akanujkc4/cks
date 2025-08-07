#!/bin/bash
set -e
export DEBIAN_FRONTEND=noninteractive

echo "[TASK 1] Disable firewall"
systemctl disable --now ufw >/dev/null 2>&1

echo "[TASK 2] Enable kernel modules"
modprobe br_netfilter
cat >/etc/modules-load.d/k8s.conf <<EOF
br_netfilter
EOF

echo "[TASK 3] Set sysctl params"
cat >/etc/sysctl.d/k8s.conf <<EOF
net.bridge.bridge-nf-call-ip6tables = 1
net.bridge.bridge-nf-call-iptables = 1
net.ipv4.ip_forward = 1
EOF
sysctl --system

echo "[TASK 4] Install containerd"
apt-get update
apt-get install -y apt-transport-https ca-certificates curl gnupg lsb-release software-properties-common

mkdir -p /etc/containerd
apt-get install -y containerd
containerd config default > /etc/containerd/config.toml
sed -i 's/SystemdCgroup = false/SystemdCgroup = true/' /etc/containerd/config.toml
systemctl restart containerd
systemctl enable containerd

echo "[TASK 5] Install Kubernetes components"
curl -fsSL https://pkgs.k8s.io/core:/stable:/v1.30/deb/Release.key | gpg --dearmor -o /etc/apt/trusted.gpg.d/kubernetes-apt-keyring.gpg
echo "deb [signed-by=/etc/apt/trusted.gpg.d/kubernetes-apt-keyring.gpg] https://pkgs.k8s.io/core:/stable:/v1.30/deb/ /" | tee /etc/apt/sources.list.d/kubernetes.list

apt-get update
apt-get install -y kubelet kubeadm kubectl
apt-mark hold kubelet kubeadm kubectl

echo "[TASK 6] Disable swap"
swapoff -a
sed -i '/swap/d' /etc/fstab
