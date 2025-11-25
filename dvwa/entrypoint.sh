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

# Démarrage de MySQL
service mariadb start

# Attendre que MySQL soit prêt
sleep 5

# Configuration de la base de données DVWA
mysql -u root <<EOF
CREATE DATABASE IF NOT EXISTS dvwa;
CREATE USER IF NOT EXISTS 'dvwa'@'localhost' IDENTIFIED BY 'p@ssw0rd';
GRANT ALL PRIVILEGES ON dvwa.* TO 'dvwa'@'localhost';
FLUSH PRIVILEGES;
EOF

# Configuration DVWA
cp /var/www/html/dvwa/config/config.inc.php.dist /var/www/html/dvwa/config/config.inc.php
sed -i "s/\$_DVWA\[ 'db_user' \] = 'dvwa';/\$_DVWA[ 'db_user' ] = 'dvwa';/" /var/www/html/dvwa/config/config.inc.php
sed -i "s/\$_DVWA\[ 'db_password' \] = 'p@ssw0rd';/\$_DVWA[ 'db_password' ] = 'p@ssw0rd';/" /var/www/html/dvwa/config/config.inc.php
sed -i "s/\$_DVWA\[ 'recaptcha_public_key' \] = '';/\$_DVWA[ 'recaptcha_public_key' ] = '6LdK7xITAAzzAAJQTfL7fu6I-0aPl8KHHieAT_yJg';/" /var/www/html/dvwa/config/config.inc.php
sed -i "s/\$_DVWA\[ 'recaptcha_private_key' \] = '';/\$_DVWA[ 'recaptcha_private_key' ] = '6LdK7xITAzzAAL_uw9YXVUOPoIHPZLfw2K1n5NVQ';/" /var/www/html/dvwa/config/config.inc.php

# Permissions
chown -R www-data:www-data /var/www/html/dvwa
chmod -R 755 /var/www/html/dvwa

# Démarrage SSH
/usr/sbin/sshd

# Démarrage Apache en premier plan (mode non-daemon pour les logs)
exec apache2 -D FOREGROUND
