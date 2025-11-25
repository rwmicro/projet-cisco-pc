#!/bin/bash
set -euo pipefail

# 1) Activer le routage IPv4
sysctl -w net.ipv4.ip_forward=1 >/dev/null

# 2) Réinitialiser iptables
iptables -F
iptables -t nat -F
iptables -X

# Politiques strictes
iptables -P INPUT DROP
iptables -P FORWARD DROP
iptables -P OUTPUT ACCEPT

# (optionnel) loopback
iptables -A INPUT -i lo -j ACCEPT

# 3) Autoriser trafic établi + ICMP
# Autorise le ping vers le firewall lui-même
iptables -I INPUT 1 -p icmp -j ACCEPT 

# Permet aux paquets de retour (réponses établies) de revenir.
iptables -A INPUT   -m conntrack --ctstate ESTABLISHED,RELATED -j ACCEPT
iptables -A FORWARD -m conntrack --ctstate ESTABLISHED,RELATED -j ACCEPT

# Autoriser l’ICMP (ping) à travers le FW (pour le routage inter-segments)
iptables -I FORWARD 1 -p icmp -j ACCEPT 

# 4) NAT par sous-réseaux (Masquerade vers le WAN)
iptables -t nat -A POSTROUTING -s 10.0.10.0/24 -o eth3 -j MASQUERADE # (LAN)
iptables -t nat -A POSTROUTING -s 10.0.20.0/24 -o eth3 -j MASQUERADE # (Internet-Interne)
iptables -t nat -A POSTROUTING -s 10.0.30.0/24 -o eth3 -j MASQUERADE # (DMZ)

# 5) Route par défaut vers le WAN
ip route replace default via 203.0.113.1

# 6) Règles de flux (Basées sur l'énoncé du TP)

# 🟢 RÈGLE DE SÉCURITÉ SSH : BLOCAGE DE TOUT NOUVEAU FLUX SSH INTER-SEGMENTS
iptables -A FORWARD -p tcp --dport 22 -m state --state NEW -j DROP 

# A) Sortie "Internet" autorisée pour tous les segments (passera par le NAT)
# 🟢 CORRECTION APPLIQUÉE : Limite l'ACCEPT à l'interface de sortie WAN (-o eth3)
# Cela empêche ces règles larges d'autoriser le trafic interne non désiré (ex: 10.0.20.x -> 10.0.30.x)
iptables -A FORWARD -s 10.0.10.0/24 -o eth3 -j ACCEPT
iptables -A FORWARD -s 10.0.20.0/24 -o eth3 -j ACCEPT
iptables -A FORWARD -s 10.0.30.0/24 -o eth3 -j ACCEPT

# B) LAN → DMZ (Autoriser HTTP/HTTPS)
# Règle maintenue pour autoriser l'accès de 10.0.10.0/24 vers les serveurs web de la DMZ
iptables -A FORWARD -s 10.0.10.0/24 -d 10.0.30.0/24 \
          -p tcp -m multiport --dports 80,443 -j ACCEPT

# C) WAN → DMZ (Exposer serveurs DMZ HTTP/HTTPS)
# ❌ Règle supprimée pour bloquer l'accès HTTP/HTTPS depuis l'Internet (WAN)
# iptables -A FORWARD -d 10.0.30.0/24 -p tcp -m multiport --dports 80,443 -j ACCEPT

### 7) Règles pour les services additionnels

# FTP : LAN → DMZ (port 21 + ports passifs)
iptables -A FORWARD -s 10.0.10.0/24 -d 10.0.30.0/24 -p tcp --dport 21 -j ACCEPT
iptables -A FORWARD -s 10.0.10.0/24 -d 10.0.30.0/24 -p tcp --dport 21100:21110 -j ACCEPT

# MySQL : LAN → DMZ (port 3306) - Pour accès depuis le LAN vers DVWA
iptables -A FORWARD -s 10.0.10.0/24 -d 10.0.30.0/24 -p tcp --dport 3306 -j ACCEPT

# Internet-Interne → DMZ (Pour permettre les tests d'attaque depuis Kali)
# HTTP/HTTPS pour tests web
iptables -A FORWARD -s 10.0.20.0/24 -d 10.0.30.0/24 -p tcp -m multiport --dports 80,443 -j ACCEPT
# FTP pour tests FTP
iptables -A FORWARD -s 10.0.20.0/24 -d 10.0.30.0/24 -p tcp --dport 21 -j ACCEPT
iptables -A FORWARD -s 10.0.20.0/24 -d 10.0.30.0/24 -p tcp --dport 21100:21110 -j ACCEPT
# MySQL pour tests d'injection
iptables -A FORWARD -s 10.0.20.0/24 -d 10.0.30.0/24 -p tcp --dport 3306 -j ACCEPT

# 🟢 Démarrer le service SSH
/usr/sbin/sshd

### 8) Garder le conteneur vivant ###
tail -f /dev/null