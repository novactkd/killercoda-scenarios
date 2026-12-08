#!/bin/bash
set -euo pipefail

# Wait until Kubernetes API and etcd static pod are ready
until kubectl -n kube-system get pod -l component=etcd -o jsonpath='{.items[0].status.phase}' 2>/dev/null | grep -q "Running"; do
  sleep 2
done

ETCD_IMAGE=$(kubectl -n kube-system get pod -l component=etcd -o jsonpath='{.items[0].spec.containers[0].image}')
ETCD_VER=$(echo "$ETCD_IMAGE" | awk -F: '{print $2}' | sed 's/-.*//')

if ! command -v etcdctl >/dev/null 2>&1 || ! command -v etcdutl >/dev/null 2>&1; then
  ARCH=$(dpkg --print-architecture)
  TARBALL="etcd-v${ETCD_VER}-linux-${ARCH}.tar.gz"
  curl -fsSL "https://github.com/etcd-io/etcd/releases/download/v${ETCD_VER}/${TARBALL}" -o "/tmp/${TARBALL}"
  tar -xzf "/tmp/${TARBALL}" -C /tmp
  install -m 0755 "/tmp/etcd-v${ETCD_VER}-linux-${ARCH}/etcdctl" /usr/local/bin/etcdctl
  install -m 0755 "/tmp/etcd-v${ETCD_VER}-linux-${ARCH}/etcdutl" /usr/local/bin/etcdutl
  rm -rf "/tmp/${TARBALL}" "/tmp/etcd-v${ETCD_VER}-linux-${ARCH}"
fi

mkdir -p /var/backups/etcd
chmod 700 /var/backups/etcd
