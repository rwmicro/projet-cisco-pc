#!/bin/bash
set -eu

# Configuration de la route par défaut
ip -4 route replace default via "$GATEWAY"

# Créer le répertoire pour vsftpd
mkdir -p /var/run/vsftpd/empty

# Démarrage SSH
/usr/sbin/sshd

# Démarrage de vsftpd en avant-plan
exec /usr/sbin/vsftpd /etc/vsftpd.conf