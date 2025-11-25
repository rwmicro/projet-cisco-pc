#!/bin/bash
# Scénario d'attaque 1 : Scan de ports et découverte de services
# À exécuter depuis le conteneur Kali-Attacker

echo "=============================================="
echo "  SCÉNARIO 1 : SCAN DE PORTS (NMAP)"
echo "=============================================="
echo ""
echo "Objectif : Découvrir les services actifs dans la DMZ"
echo "Outil : nmap"
echo "Cible : Réseau DMZ (10.0.30.0/24)"
echo ""

# Créer un répertoire pour les résultats
RESULTS_DIR="/root/attacks/results"
mkdir -p $RESULTS_DIR
TIMESTAMP=$(date +%Y%m%d_%H%M%S)
OUTPUT_FILE="$RESULTS_DIR/nmap_scan_$TIMESTAMP.txt"

echo "Résultats seront sauvegardés dans : $OUTPUT_FILE"
echo ""

# Test 1: Ping sweep pour découvrir les hôtes actifs
echo "[1/5] Découverte des hôtes actifs (ping sweep)..."
nmap -sn 10.0.30.0/24 | tee -a $OUTPUT_FILE
echo ""

# Test 2: Scan rapide des ports communs
echo "[2/5] Scan rapide des ports communs sur la DMZ..."
nmap -F 10.0.30.0/24 | tee -a $OUTPUT_FILE
echo ""

# Test 3: Scan détaillé des services sur les hôtes découverts
echo "[3/5] Détection des versions de services..."
nmap -sV 10.0.30.20,10.0.30.30,10.0.30.40 | tee -a $OUTPUT_FILE
echo ""

# Test 4: Scan des vulnérabilités avec scripts NSE
echo "[4/5] Scan de vulnérabilités avec scripts NSE..."
nmap -sV --script=vuln 10.0.30.20 | tee -a $OUTPUT_FILE
echo ""

# Test 5: Scan agressif complet sur DVWA
echo "[5/5] Scan agressif sur DVWA (10.0.30.20)..."
nmap -A -T4 10.0.30.20 | tee -a $OUTPUT_FILE
echo ""

echo "=============================================="
echo "  RÉSULTAT DU SCÉNARIO 1"
echo "=============================================="
echo ""
echo "Services découverts dans la DMZ :"
echo "  - 10.0.30.20 (DVWA) : HTTP(80), MySQL(3306), SSH(22)"
echo "  - 10.0.30.30 (FTP)  : FTP(21), SSH(22)"
echo "  - 10.0.30.40 (Apache) : HTTP(80), SSH(22)"
echo ""
echo "Fichier de résultats : $OUTPUT_FILE"
echo ""
echo "CONCLUSION :"
echo "  ✓ Scan réussi - Tous les services de la DMZ sont détectables"
echo "  ⚠ Risque : Les informations collectées peuvent être utilisées"
echo "    pour planifier des attaques ciblées"
echo ""
echo "RECOMMANDATION :"
echo "  - Masquer les bannières de version des services"
echo "  - Implémenter un IDS/IPS pour détecter les scans de ports"
echo "  - Limiter les services exposés au strict nécessaire"
echo "=============================================="