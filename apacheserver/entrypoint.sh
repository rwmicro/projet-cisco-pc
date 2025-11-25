#!/bin/bash
set -eu

# Définir les variables Apache nécessaires
export APACHE_CONFDIR=/etc/apache2
export APACHE_RUN_USER=www-data
export APACHE_RUN_GROUP=www-data
export APACHE_RUN_DIR=/var/run/apache2
export APACHE_PID_FILE=$APACHE_RUN_DIR/apache2.pid
export APACHE_LOCK_DIR=/var/lock/apache2
export APACHE_LOG_DIR=/var/log/apache2

# Créer les répertoires nécessaires
mkdir -p $APACHE_RUN_DIR $APACHE_LOCK_DIR

# Configuration de la route par défaut
ip -4 route replace default via "$GATEWAY"

# Démarrage SSH
/usr/sbin/sshd

# Démarrage Apache en premier plan
exec apache2 -D FOREGROUND
