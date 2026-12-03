#!/bin/bash
PATH=/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin
export PATH
export DEBIAN_FRONTEND=noninteractive
set -o pipefail

cd /root || exit 1

apt-get update 2>&1 | tee /root/kali-upgrade.log
RC=$?
if [ "$RC" -ne 0 ]; then
  echo "APT_UPDATE_FAILED=$RC"
  exit "$RC"
fi

apt-get -y \
  -o Dpkg::Options::=--force-confdef \
  -o Dpkg::Options::=--force-confold \
  upgrade 2>&1 | tee -a /root/kali-upgrade.log
RC=$?

echo "APT_UPGRADE_RC=$RC"
exit "$RC"
