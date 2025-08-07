#!/bin/bash
set -e

echo "[TASK 1] Wait for join script"
for i in {1..150}; do
    if [ -f /vagrant/joincluster.sh ]; then
        break
    fi
    sleep 2
done

if [ ! -f /vagrant/joincluster.sh ]; then
    echo "Join script not found after waiting. Exiting."
    exit 1
fi

echo "[TASK 2] Join the cluster"
/vagrant/joincluster.sh
