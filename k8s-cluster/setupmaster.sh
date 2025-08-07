#!/bin/bash
set -e

echo "[TASK 1] Initialize Kubernetes Cluster"
kubeadm init \
  --apiserver-advertise-address=192.168.56.2 \
  --pod-network-cidr=192.168.0.0/16 \
  >> /root/kubeinit.log 2>&1

echo "[TASK 2] Setup kubeconfig"
mkdir -p $HOME/.kube
cp -i /etc/kubernetes/admin.conf $HOME/.kube/config
chown $(id -u):$(id -g) $HOME/.kube/config

echo "[TASK 3] Install Calico CNI"
kubectl apply -f https://raw.githubusercontent.com/projectcalico/calico/v3.27.3/manifests/calico.yaml

echo "[TASK 4] Generate join script"
kubeadm token create --print-join-command > /vagrant/joincluster.sh
chmod +x /vagrant/joincluster.sh
