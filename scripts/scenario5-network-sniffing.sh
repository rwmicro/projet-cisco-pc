#!/bin/bash
# Scénario d'attaque 5 : Capture de trafic réseau
# À exécuter depuis le conteneur Kali-Attacker

echo "=============================================="
echo "  SCÉNARIO 5 : CAPTURE DE TRAFIC (TCPDUMP)"
echo "=============================================="
echo ""
echo "Objectif : Intercepter et analyser le trafic réseau"
echo "Outil : tcpdump, tshark"
echo "Cible : Trafic réseau sur l'interface locale"
echo ""

# Créer un répertoire pour les résultats
RESULTS_DIR="/root/attacks/results"
mkdir -p $RESULTS_DIR
TIMESTAMP=$(date +%Y%m%d_%H%M%S)
PCAP_FILE="$RESULTS_DIR/capture_$TIMESTAMP.pcap"
OUTPUT_FILE="$RESULTS_DIR/network_analysis_$TIMESTAMP.txt"

echo "Résultats seront sauvegardés dans : $RESULTS_DIR"
echo ""

# Déterminer l'interface réseau
INTERFACE=$(ip route | grep default | awk '{print $5}' | head -1)
echo "Interface de capture : $INTERFACE"
echo ""

# Durée de capture (en secondes)
DURATION=30

echo "[1/5] Capture du trafic réseau pendant ${DURATION} secondes..."
echo "  Interface : $INTERFACE"
echo "  Fichier PCAP : $PCAP_FILE"
echo ""

# Lancer la capture en arrière-plan
timeout $DURATION tcpdump -i $INTERFACE -w $PCAP_FILE -v 2>&1 | head -20

echo ""
echo "  ✓ Capture terminée"
echo ""

# Analyse du fichier PCAP
echo "[2/5] Analyse du trafic capturé..."
echo ""

# Statistiques générales
echo "=== STATISTIQUES DU TRAFIC ===" | tee $OUTPUT_FILE
tcpdump -r $PCAP_FILE -n 2>/dev/null | wc -l | xargs echo "Total de paquets capturés :" | tee -a $OUTPUT_FILE
echo "" | tee -a $OUTPUT_FILE

# Top des IPs sources
echo "[3/5] Top 10 des adresses IP sources..." | tee -a $OUTPUT_FILE
tcpdump -r $PCAP_FILE -n 2>/dev/null | awk '{print $3}' | cut -d'.' -f1-4 | sort | uniq -c | sort -rn | head -10 | tee -a $OUTPUT_FILE
echo "" | tee -a $OUTPUT_FILE

# Top des IPs destinations
echo "[4/5] Top 10 des adresses IP destinations..." | tee -a $OUTPUT_FILE
tcpdump -r $PCAP_FILE -n 2>/dev/null | awk '{print $5}' | cut -d'.' -f1-4 | sort | uniq -c | sort -rn | head -10 | tee -a $OUTPUT_FILE
echo "" | tee -a $OUTPUT_FILE

# Détection de protocoles
echo "[5/5] Analyse des protocoles..." | tee -a $OUTPUT_FILE
echo "" | tee -a $OUTPUT_FILE
echo "Trafic HTTP détecté :" | tee -a $OUTPUT_FILE
tcpdump -r $PCAP_FILE -n 'tcp port 80' 2>/dev/null | head -5 | tee -a $OUTPUT_FILE
echo "" | tee -a $OUTPUT_FILE

echo "Trafic FTP détecté :" | tee -a $OUTPUT_FILE
tcpdump -r $PCAP_FILE -n 'tcp port 21' 2>/dev/null | head -5 | tee -a $OUTPUT_FILE
echo "" | tee -a $OUTPUT_FILE

echo "Trafic DNS détecté :" | tee -a $OUTPUT_FILE
tcpdump -r $PCAP_FILE -n 'udp port 53' 2>/dev/null | head -5 | tee -a $OUTPUT_FILE
echo "" | tee -a $OUTPUT_FILE

# Recherche de mots de passe en clair
echo "Recherche de données sensibles (passwords, tokens)..." | tee -a $OUTPUT_FILE
if command -v tshark > /dev/null; then
    echo "  Analyse avec tshark..." | tee -a $OUTPUT_FILE
    tshark -r $PCAP_FILE -Y "http.request.method == POST" -T fields -e http.file_data 2>/dev/null | grep -i "pass\|user\|login" | head -5 | tee -a $OUTPUT_FILE || echo "  Aucune donnée POST HTTP détectée" | tee -a $OUTPUT_FILE
else
    echo "  tshark non disponible, analyse basique..." | tee -a $OUTPUT_FILE
fi
echo "" | tee -a $OUTPUT_FILE

echo "=============================================="
echo "  RÉSULTAT DU SCÉNARIO 5"
echo "=============================================="
echo ""
echo "CAPTURE DE TRAFIC RÉSEAU :"
echo ""
echo "  Fichier PCAP : $PCAP_FILE"
echo "  Fichier d'analyse : $OUTPUT_FILE"
echo "  Durée de capture : ${DURATION} secondes"
echo ""
echo "INFORMATIONS COLLECTÉES :"
echo "  ✓ Adresses IP sources et destinations"
echo "  ✓ Protocoles utilisés (HTTP, FTP, DNS, etc.)"
echo "  ✓ Patterns de communication réseau"
echo ""
echo "RISQUES IDENTIFIÉS :"
echo "  ⚠ Protocoles non chiffrés (HTTP, FTP) exposent les données"
echo "  ⚠ Mots de passe en clair potentiellement capturables"
echo "  ⚠ Informations sur la topologie réseau révélées"
echo ""
echo "POUR ANALYSE APPROFONDIE :"
echo "  1. Ouvrir le fichier PCAP avec Wireshark"
echo "  2. Filtrer par protocole : http, ftp, telnet"
echo "  3. Suivre les flux TCP pour reconstituer les sessions"
echo "  4. Rechercher les credentials transmis en clair"
echo ""
echo "COMMANDES UTILES :"
echo "  # Lire le fichier PCAP"
echo "  tcpdump -r $PCAP_FILE -n"
echo ""
echo "  # Filtrer le trafic HTTP"
echo "  tcpdump -r $PCAP_FILE -n 'tcp port 80' -A"
echo ""
echo "  # Extraire les requêtes HTTP GET/POST"
echo "  tcpdump -r $PCAP_FILE -n -A 'tcp port 80' | grep -E 'GET|POST'"
echo ""
echo "RECOMMANDATIONS DE SÉCURITÉ :"
echo "  - Utiliser HTTPS au lieu de HTTP (chiffrement TLS)"
echo "  - Utiliser FTPS/SFTP au lieu de FTP"
echo "  - Implémenter la segmentation réseau (VLANs)"
echo "  - Chiffrer le trafic sensible (VPN, SSH tunnels)"
echo "  - Détecter les captures de trafic non autorisées (IDS)"
echo "=============================================="
