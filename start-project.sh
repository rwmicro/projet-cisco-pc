#!/bin/bash
# Script de démarrage automatisé du projet

set -e

# Couleurs
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

echo -e "${BLUE}=============================================="
echo "  MINI-PROJET RÉSEAU VIRTUEL DOCKER"
echo "  Script de Démarrage Automatisé"
echo -e "==============================================\n${NC}"

# Vérifier que Docker est installé
if ! command -v docker &> /dev/null; then
    echo -e "${RED}❌ Docker n'est pas installé !${NC}"
    echo "Installer Docker : https://docs.docker.com/get-docker/"
    exit 1
fi

# Vérifier que Docker Compose est installé
if ! command -v docker compose &> /dev/null; then
    echo -e "${RED}❌ Docker Compose n'est pas installé !${NC}"
    echo "Installer Docker Compose : https://docs.docker.com/compose/install/"
    exit 1
fi

echo -e "${GREEN}✓ Docker est installé${NC}"
echo -e "${GREEN}✓ Docker Compose est installé${NC}\n"

# Vérifier que nous sommes dans le bon répertoire
if [ ! -f "docker-compose.yaml" ]; then
    echo -e "${RED}❌ Fichier docker-compose.yaml non trouvé !${NC}"
    echo "Veuillez exécuter ce script depuis le répertoire du projet."
    exit 1
fi

echo -e "${BLUE}[1/5] Vérification des fichiers du projet...${NC}"
sleep 1

REQUIRED_DIRS=("routerfw" "pclan" "pcinternetinside" "pcdmz" "dvwa" "ftpserver" "apacheserver" "kali-attacker" "scripts")
MISSING=0

for dir in "${REQUIRED_DIRS[@]}"; do
    if [ -d "$dir" ]; then
        echo -e "  ${GREEN}✓${NC} $dir/"
    else
        echo -e "  ${RED}✗${NC} $dir/ (manquant)"
        MISSING=1
    fi
done

if [ $MISSING -eq 1 ]; then
    echo -e "\n${RED}❌ Certains répertoires sont manquants !${NC}"
    exit 1
fi

echo -e "\n${GREEN}✓ Tous les fichiers sont présents${NC}\n"

# Menu interactif
echo -e "${YELLOW}Que voulez-vous faire ?${NC}"
echo "  1) Construire et démarrer (première fois)"
echo "  2) Démarrer (déjà construit)"
echo "  3) Redémarrer"
echo "  4) Arrêter"
echo "  5) Nettoyer complètement"
echo "  6) Voir les logs"
echo "  7) Afficher les credentials"
echo -n "Choix [1-7] : "
read CHOICE

case $CHOICE in
    1)
        echo -e "\n${BLUE}[2/5] Construction des images Docker...${NC}"
        echo -e "${YELLOW}⚠ Cela peut prendre 20-30 minutes pour Kali Linux${NC}\n"
        docker compose  build

        echo -e "\n${BLUE}[3/5] Démarrage des conteneurs...${NC}\n"
        docker compose  up -d

        echo -e "\n${BLUE}[4/5] Vérification de l'état des conteneurs...${NC}\n"
        sleep 3
        docker compose  ps

        echo -e "\n${BLUE}[5/5] Test de connectivité basique...${NC}\n"
        sleep 5
        echo "Test ping depuis PC-LAN vers DVWA..."
        docker exec projet-cisco-pc-lan-1 ping -c 3 10.0.30.20 2>/dev/null && echo -e "${GREEN}✓ Ping OK${NC}" || echo -e "${RED}✗ Ping échec${NC}"

        echo ""
        echo "Test HTTP vers DVWA..."
        docker exec projet-cisco-pc-lan-1 curl -s http://10.0.30.20 | head -5 > /dev/null && echo -e "${GREEN}✓ HTTP OK${NC}" || echo -e "${RED}✗ HTTP échec${NC}"

        echo -e "\n${GREEN}=============================================="
        echo "  ✓ PROJET DÉMARRÉ AVEC SUCCÈS !"
        echo -e "==============================================\n${NC}"

        echo -e "${YELLOW}Prochaines étapes :${NC}"
        echo "  1. Consulter le README.md pour la documentation"
        echo "  2. Consulter QUICKSTART.md pour commencer rapidement"
        echo "  3. Se connecter à Kali : docker exec -it projet-cisco-kali-attacker-1 bash"
        echo "  4. Copier les scripts : docker cp scripts/ projet-cisco-kali-attacker-1:/root/attacks/"
        echo ""
        ;;

    2)
        echo -e "\n${BLUE}Démarrage des conteneurs...${NC}\n"
        docker compose  up -d
        sleep 3
        docker compose  ps
        echo -e "\n${GREEN}✓ Conteneurs démarrés${NC}\n"
        ;;

    3)
        echo -e "\n${BLUE}Redémarrage des conteneurs...${NC}\n"
        docker compose  restart
        sleep 3
        docker compose  ps
        echo -e "\n${GREEN}✓ Conteneurs redémarrés${NC}\n"
        ;;

    4)
        echo -e "\n${BLUE}Arrêt des conteneurs...${NC}\n"
        docker compose  down
        echo -e "\n${GREEN}✓ Conteneurs arrêtés${NC}\n"
        ;;

    5)
        echo -e "\n${RED}⚠ ATTENTION : Cela va supprimer tous les conteneurs, volumes et images !${NC}"
        echo -n "Êtes-vous sûr ? (oui/non) : "
        read CONFIRM
        if [ "$CONFIRM" = "oui" ]; then
            echo -e "\n${BLUE}Nettoyage complet...${NC}\n"
            docker compose  down -v --rmi all
            echo -e "\n${GREEN}✓ Nettoyage terminé${NC}\n"
        else
            echo -e "\n${YELLOW}Annulé${NC}\n"
        fi
        ;;

    6)
        echo -e "\n${BLUE}Logs disponibles :${NC}\n"
        echo "  1) router-fw"
        echo "  2) pc-lan"
        echo "  3) kali-attacker"
        echo "  4) dvwa"
        echo "  5) ftp-server"
        echo "  6) apache-server"
        echo "  7) Tous"
        echo -n "Choix [1-7] : "
        read LOG_CHOICE

        case $LOG_CHOICE in
            1) docker logs projet-cisco-router-fw-1 ;;
            2) docker logs projet-cisco-pc-lan-1 ;;
            3) docker logs projet-cisco-kali-attacker-1 ;;
            4) docker logs projet-cisco-dvwa-1 ;;
            5) docker logs projet-cisco-ftp-server-1 ;;
            6) docker logs projet-cisco-apache-server-1 ;;
            7) docker compose  logs ;;
            *) echo "Choix invalide" ;;
        esac
        ;;

    7)
        echo -e "\n${BLUE}=============================================="
        echo "  CREDENTIALS DU PROJET"
        echo -e "==============================================\n${NC}"

        echo -e "${YELLOW}SSH (tous conteneurs) :${NC}"
        echo "  Username: root"
        echo "  Password: root"
        echo ""

        echo -e "${YELLOW}DVWA Web Interface :${NC}"
        echo "  URL: http://10.0.30.20"
        echo "  Username: admin"
        echo "  Password: password"
        echo ""

        echo -e "${YELLOW}FTP Server :${NC}"
        echo "  Host: 10.0.30.30"
        echo "  Username: ftpuser"
        echo "  Password: ftppass"
        echo ""

        echo -e "${YELLOW}MySQL (DVWA) :${NC}"
        echo "  Host: 10.0.30.20"
        echo "  Database: dvwa"
        echo "  Username: dvwa"
        echo "  Password: p@ssw0rd"
        echo ""

        echo "Pour plus de détails, voir CREDENTIALS.md"
        echo ""
        ;;

    *)
        echo -e "\n${RED}Choix invalide${NC}\n"
        exit 1
        ;;
esac

echo -e "${BLUE}Terminé !${NC}\n"
