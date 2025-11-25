#!/bin/bash
# Script de test des règles de filtrage du firewall
# À exécuter depuis différents segments réseau

echo "=============================================="
echo "  TESTS DES RÈGLES DE FILTRAGE"
echo "=============================================="
echo ""

# Couleurs
GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

# Fonction de test de connexion
test_connection() {
    local source=$1
    local dest=$2
    local port=$3
    local expected=$4
    local service=$5

    echo -n "[$source → $dest:$port ($service)] : "

    if timeout 3 bash -c "cat < /dev/null > /dev/tcp/$dest/$port" 2>/dev/null; then
        if [ "$expected" = "ALLOW" ]; then
            echo -e "${GREEN}✓ AUTORISÉ (attendu)${NC}"
        else
            echo -e "${RED}✗ AUTORISÉ (devrait être bloqué!)${NC}"
        fi
    else
        if [ "$expected" = "BLOCK" ]; then
            echo -e "${GREEN}✓ BLOQUÉ (attendu)${NC}"
        else
            echo -e "${RED}✗ BLOQUÉ (devrait être autorisé!)${NC}"
        fi
    fi
}

echo -e "${BLUE}=== Test 1: Accès LAN → DMZ ===${NC}"
echo "Depuis le LAN, on devrait pouvoir accéder à HTTP/HTTPS/FTP/MySQL de la DMZ"
echo ""

test_connection "LAN" "10.0.30.20" "80" "ALLOW" "HTTP DVWA"
test_connection "LAN" "10.0.30.20" "443" "ALLOW" "HTTPS DVWA"
test_connection "LAN" "10.0.30.30" "21" "ALLOW" "FTP"
test_connection "LAN" "10.0.30.20" "3306" "ALLOW" "MySQL"
echo ""

echo -e "${BLUE}=== Test 2: SSH inter-segments bloqué ===${NC}"
echo "Les nouvelles connexions SSH entre segments doivent être bloquées"
echo ""

test_connection "LAN" "10.0.30.20" "22" "BLOCK" "SSH vers DVWA"
test_connection "Internet-Interne" "10.0.30.30" "22" "BLOCK" "SSH vers FTP"
echo ""

echo -e "${BLUE}=== Test 3: Accès Internet-Interne → DMZ ===${NC}"
echo "Kali peut accéder aux services de la DMZ pour les tests d'attaque"
echo ""

test_connection "Internet-Interne" "10.0.30.20" "80" "ALLOW" "HTTP DVWA"
test_connection "Internet-Interne" "10.0.30.40" "80" "ALLOW" "HTTP Apache"
test_connection "Internet-Interne" "10.0.30.30" "21" "ALLOW" "FTP"
echo ""

echo -e "${BLUE}=== Test 4: Isolation des segments ===${NC}"
echo "Les segments ne doivent pas communiquer entre eux (sauf via règles)"
echo ""

test_connection "LAN" "10.0.20.10" "22" "BLOCK" "LAN → Internet-Interne"
test_connection "Internet-Interne" "10.0.10.10" "22" "BLOCK" "Internet-Interne → LAN"
echo ""

echo -e "${BLUE}=== Test 5: Accès Internet ===${NC}"
echo "Tous les segments doivent pouvoir accéder à Internet (via NAT)"
echo ""

echo -n "Test ping vers Google DNS: "
if ping -c 2 -W 2 8.8.8.8 > /dev/null 2>&1; then
    echo -e "${GREEN}✓ OK${NC}"
else
    echo -e "${RED}✗ ÉCHEC${NC}"
fi
echo ""

echo "=============================================="
echo "  FIN DES TESTS DE FILTRAGE"
echo "=============================================="
