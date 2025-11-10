#!/bin/bash

# Script de création automatique du projet Xcode StatsMonitor
# Usage: ./create_xcode_project.sh

set -e

echo "🚀 Création du projet StatsMonitor..."

PROJECT_DIR="$(cd "$(dirname "$0")" && pwd)"
PROJECT_NAME="StatsMonitor"

# Couleurs pour l'output
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

echo -e "${BLUE}📁 Répertoire du projet: ${PROJECT_DIR}${NC}"

# Vérifier que Xcode est installé
if ! command -v xcodebuild &> /dev/null; then
    echo -e "${YELLOW}⚠️  Xcode n'est pas installé ou xcodebuild n'est pas dans le PATH${NC}"
    echo "Veuillez installer Xcode depuis l'App Store"
    exit 1
fi

# Vérifier que les fichiers sources existent
if [ ! -f "${PROJECT_DIR}/StatsMonitor/StatsMonitorApp.swift" ]; then
    echo -e "${YELLOW}⚠️  Les fichiers sources n'ont pas été trouvés${NC}"
    echo "Assurez-vous que le dossier StatsMonitor/ contient tous les fichiers Swift"
    exit 1
fi

echo -e "${GREEN}✓${NC} Fichiers sources trouvés"

# Instructions pour l'utilisateur
echo ""
echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo -e "${BLUE}                CRÉATION DU PROJET XCODE                ${NC}"
echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo ""
echo "Malheureusement, la création d'un projet Xcode complet nécessite"
echo "quelques étapes manuelles dans l'interface Xcode."
echo ""
echo -e "${GREEN}📝 Suivez ces étapes :${NC}"
echo ""
echo "1️⃣  Ouvrez Xcode"
echo "2️⃣  File → New → Project"
echo "3️⃣  Choisissez : macOS → App"
echo "4️⃣  Configuration :"
echo "    • Product Name: StatsMonitor"
echo "    • Interface: SwiftUI"
echo "    • Language: Swift"
echo "    • Deployment Target: macOS 13.0"
echo "5️⃣  Sauvegardez dans : ${PROJECT_DIR}"
echo "6️⃣  Supprimez les fichiers générés par défaut"
echo "7️⃣  Glissez-déposez le dossier StatsMonitor/ dans Xcode"
echo "8️⃣  Dans Info.plist, ajoutez : LSUIElement = YES"
echo "9️⃣  Build & Run (Cmd + R)"
echo ""
echo -e "${YELLOW}📖 Pour des instructions détaillées, consultez SETUP.md${NC}"
echo ""
echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo ""

# Ouvrir Xcode si disponible
if command -v open &> /dev/null; then
    echo -e "${GREEN}Voulez-vous ouvrir Xcode maintenant ? (o/n)${NC}"
    read -r response
    if [[ "$response" =~ ^([oO][uU][iI]|[oO])$ ]]; then
        open -a Xcode
        echo -e "${GREEN}✓${NC} Xcode ouvert"
    fi
fi

# Ouvrir le guide de setup
echo ""
echo -e "${GREEN}Voulez-vous ouvrir le guide de setup (SETUP.md) ? (o/n)${NC}"
read -r response
if [[ "$response" =~ ^([oO][uU][iI]|[oO])$ ]]; then
    if [ -f "${PROJECT_DIR}/SETUP.md" ]; then
        open "${PROJECT_DIR}/SETUP.md"
        echo -e "${GREEN}✓${NC} Guide de setup ouvert"
    fi
fi

echo ""
echo -e "${GREEN}✨ Prêt à créer votre application de monitoring système !${NC}"
echo ""
