#!/bin/sh
set -eu
ip -4 route replace default via "$GATEWAY"
/usr/sbin/sshd

/usr/sbin/nginx
exec tail -f /dev/null