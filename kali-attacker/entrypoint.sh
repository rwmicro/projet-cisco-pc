#!/bin/bash
set -eu

# Configuration de la route par défaut
ip -4 route replace default via "$GATEWAY"

echo "================================================"
echo "  Kali Linux - Machine d'attaque"
echo "================================================"
echo "Outils disponibles:"
echo "  - nmap : Scan de ports et détection de services"
echo "  - hydra : Attaque par force brute"
echo "  - sqlmap : Injection SQL"
echo "  - nikto : Scanner de vulnérabilités web"
echo "  - metasploit : Framework d'exploitation"
echo "  - dirb/gobuster : Découverte de répertoires"
echo "  - tcpdump/tshark : Capture de paquets"
echo "================================================"
echo ""

# Garder le conteneur vivant
exec tail -f /dev/null