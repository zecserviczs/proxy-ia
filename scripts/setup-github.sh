#!/bin/bash

# 🚀 Script de configuration GitHub pour Architecture Commerce Proxi-IA
# Ce script vous aide à créer et configurer les 3 dépôts GitHub

echo "🚀 Configuration GitHub pour Architecture Commerce Proxi-IA"
echo "=========================================================="
echo ""

# Configuration Git globale (si pas déjà configuré)
echo "📝 Configuration Git globale..."
read -p "Votre nom GitHub: " GITHUB_NAME
read -p "Votre email GitHub: " GITHUB_EMAIL

git config --global user.name "$GITHUB_NAME"
git config --global user.email "$GITHUB_EMAIL"

echo "✅ Git configuré pour: $GITHUB_NAME <$GITHUB_EMAIL>"
echo ""

# Instructions pour créer les dépôts
echo "📋 Instructions pour créer les dépôts GitHub:"
echo "============================================="
echo ""

echo "1️⃣ DÉPÔT PRINCIPAL (architecture-commerce-proxi-ia)"
echo "   - Allez sur: https://github.com/new"
echo "   - Nom: architecture-commerce-proxi-ia"
echo "   - Description: Plateforme e-commerce avancée avec IA intégrée"
echo "   - Public ou Privé (selon votre choix)"
echo "   - Ne pas initialiser avec README (nous l'avons déjà)"
echo ""

echo "2️⃣ DÉPÔT BACKEND (commerce-proxi-ia-backend)"
echo "   - Allez sur: https://github.com/new"
echo "   - Nom: commerce-proxi-ia-backend"
echo "   - Description: Backend Spring Boot avec microservices et IA"
echo "   - Public ou Privé"
echo ""

echo "3️⃣ DÉPÔT FRONTEND (commerce-proxi-ia-frontend)"
echo "   - Allez sur: https://github.com/new"
echo "   - Nom: commerce-proxi-ia-frontend"
echo "   - Description: Frontend Angular 17 avec design moderne"
echo "   - Public ou Privé"
echo ""

echo "4️⃣ DÉPÔT MOBILE (commerce-proxi-ia-mobile)"
echo "   - Allez sur: https://github.com/new"
echo "   - Nom: commerce-proxi-ia-mobile"
echo "   - Description: Application mobile Flutter avec fonctionnalités IA"
echo "   - Public ou Privé"
echo ""

echo "⏳ Une fois les dépôts créés, appuyez sur Entrée pour continuer..."
read

# Configuration du dépôt principal
echo ""
echo "🔧 Configuration du dépôt principal..."
read -p "URL du dépôt principal (ex: https://github.com/votre-username/architecture-commerce-proxi-ia.git): " MAIN_REPO_URL

if [ ! -z "$MAIN_REPO_URL" ]; then
    git remote add origin "$MAIN_REPO_URL"
    echo "✅ Remote origin ajouté: $MAIN_REPO_URL"
else
    echo "⚠️  Aucune URL fournie, dépôt principal non configuré"
fi

echo ""
echo "🎯 Prochaines étapes:"
echo "====================="
echo ""

echo "1. Créez les 3 dépôts sur GitHub (suivez les instructions ci-dessus)"
echo "2. Exécutez: ./scripts/push-to-github.sh"
echo "3. Ou suivez les instructions manuelles ci-dessous"
echo ""

echo "📚 Instructions manuelles:"
echo "=========================="
echo ""

echo "Pour le dépôt principal:"
echo "  git remote add origin $MAIN_REPO_URL"
echo "  git push -u origin main"
echo ""

echo "Pour créer les sous-dépôts:"
echo "  # Backend"
echo "  cd backend"
echo "  git init"
echo "  git add ."
echo "  git commit -m '🚀 Backend Spring Boot avec IA'"
echo "  git remote add origin https://github.com/votre-username/commerce-proxi-ia-backend.git"
echo "  git push -u origin main"
echo ""

echo "  # Frontend"
echo "  cd ../frontend"
echo "  git init"
echo "  git add ."
echo "  git commit -m '🚀 Frontend Angular 17 moderne'"
echo "  git remote add origin https://github.com/votre-username/commerce-proxi-ia-frontend.git"
echo "  git push -u origin main"
echo ""

echo "  # Mobile"
echo "  cd ../mobile"
echo "  git init"
echo "  git add ."
echo "  git commit -m '🚀 Application mobile Flutter avec IA'"
echo "  git remote add origin https://github.com/votre-username/commerce-proxi-ia-mobile.git"
echo "  git push -u origin main"
echo ""

echo "✅ Configuration terminée !"
echo "🎉 Vos projets sont prêts pour GitHub !"
