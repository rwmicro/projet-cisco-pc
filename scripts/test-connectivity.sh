#!/bin/bash
# Script de test de connectivité réseau
# À exécuter depuis les différents conteneurs pour vérifier le routage

echo "=============================================="
echo "  TESTS DE CONNECTIVITÉ RÉSEAU"
echo "=============================================="
echo ""

# Couleurs pour les résultats
GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Fonction de test de ping
test_ping() {
    local ip=$1
    local nom=$2
    echo -n "Test ping vers $nom ($ip): "
    if ping -c 2 -W 2 $ip > /dev/null 2>&1; then
        echo -e "${GREEN}✓ OK${NC}"
        return 0
    else
        echo -e "${RED}✗ ÉCHEC${NC}"
        return 1
    fi
}

# Fonction de test de port TCP
test_port() {
    local ip=$1
    local port=$2
    local service=$3
    echo -n "Test $service sur $ip:$port: "
    if timeout 3 bash -c "cat < /dev/null > /dev/tcp/$ip/$port" 2>/dev/null; then
        echo -e "${GREEN}✓ OUVERT${NC}"
        return 0
    else
        echo -e "${RED}✗ FERMÉ${NC}"
        return 1
    fi
}

echo "=== Tests de connectivité basique ==="
echo ""

# Tests vers le routeur/firewall
test_ping "10.0.10.254" "RouterFW (LAN)"
test_ping "10.0.20.254" "RouterFW (Internet-Interne)"
test_ping "10.0.30.254" "RouterFW (DMZ)"
echo ""

# Tests vers les machines du réseau
test_ping "10.0.10.10" "PC-LAN"
test_ping "10.0.20.10" "PC-Internet-Inside"
test_ping "10.0.20.20" "Kali-Attacker"
test_ping "10.0.30.10" "PC-DMZ"
echo ""

# Tests vers les serveurs de la DMZ
test_ping "10.0.30.20" "DVWA"
test_ping "10.0.30.30" "FTP Server"
test_ping "10.0.30.40" "Apache Server"
echo ""

# Test de connectivité Internet
echo "=== Test de connectivité Internet ==="
test_ping "8.8.8.8" "Google DNS"
echo ""

# Tests des services
echo "=== Tests des services DMZ ==="
echo ""

test_port "10.0.30.10" "22" "SSH (PC-DMZ)"
test_port "10.0.30.10" "80" "Nginx (PC-DMZ)"
echo ""

test_port "10.0.30.20" "22" "SSH (DVWA)"
test_port "10.0.30.20" "80" "HTTP (DVWA)"
test_port "10.0.30.20" "3306" "MySQL (DVWA)"
echo ""

test_port "10.0.30.30" "21" "FTP"
test_port "10.0.30.30" "22" "SSH (FTP Server)"
echo ""

test_port "10.0.30.40" "80" "HTTP (Apache)"
test_port "10.0.30.40" "22" "SSH (Apache Server)"
echo ""

echo "=============================================="
echo "  FIN DES TESTS"
echo "=============================================="
