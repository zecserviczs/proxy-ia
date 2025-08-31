#!/bin/bash

# 🚀 Script de push automatique vers GitHub
# Ce script pousse tous les projets vers leurs dépôts GitHub respectifs

echo "🚀 Push automatique vers GitHub - Architecture Commerce Proxi-IA"
echo "================================================================"
echo ""

# Vérification que nous sommes dans le bon répertoire
if [ ! -f "README.md" ] || [ ! -d "backend" ] || [ ! -d "frontend" ] || [ ! -d "mobile" ]; then
    echo "❌ Erreur: Ce script doit être exécuté depuis la racine du projet"
    echo "   Répertoire actuel: $(pwd)"
    echo "   Répertoires attendus: backend/, frontend/, mobile/"
    exit 1
fi

# Configuration des URLs des dépôts
echo "📝 Configuration des dépôts GitHub..."
echo ""

read -p "URL du dépôt principal (ex: https://github.com/votre-username/architecture-commerce-proxi-ia.git): " MAIN_REPO_URL
read -p "URL du dépôt backend (ex: https://github.com/votre-username/commerce-proxi-ia-backend.git): " BACKEND_REPO_URL
read -p "URL du dépôt frontend (ex: https://github.com/votre-username/commerce-proxi-ia-frontend.git): " FRONTEND_REPO_URL
read -p "URL du dépôt mobile (ex: https://github.com/votre-username/commerce-proxi-ia-mobile.git): " MOBILE_REPO_URL

echo ""
echo "🔍 Vérification des URLs..."
echo "Principal: $MAIN_REPO_URL"
echo "Backend: $BACKEND_REPO_URL"
echo "Frontend: $FRONTEND_REPO_URL"
echo "Mobile: $MOBILE_REPO_URL"
echo ""

read -p "✅ Les URLs sont-elles correctes ? (y/N): " CONFIRM
if [[ ! $CONFIRM =~ ^[Yy]$ ]]; then
    echo "❌ Annulé par l'utilisateur"
    exit 1
fi

echo ""
echo "🚀 Début du processus de push..."
echo "================================"

# 1. Push du dépôt principal
echo ""
echo "1️⃣ Push du dépôt principal..."
if [ ! -z "$MAIN_REPO_URL" ]; then
    # Vérifier si le remote existe déjà
    if git remote get-url origin >/dev/null 2>&1; then
        git remote set-url origin "$MAIN_REPO_URL"
    else
        git remote add origin "$MAIN_REPO_URL"
    fi
    
    echo "   Pushing vers: $MAIN_REPO_URL"
    git push -u origin main
    if [ $? -eq 0 ]; then
        echo "   ✅ Dépôt principal poussé avec succès !"
    else
        echo "   ❌ Erreur lors du push du dépôt principal"
    fi
else
    echo "   ⚠️  Aucune URL fournie pour le dépôt principal"
fi

# 2. Push du backend
echo ""
echo "2️⃣ Push du backend..."
if [ ! -z "$BACKEND_REPO_URL" ]; then
    cd backend
    
    # Initialiser Git si nécessaire
    if [ ! -d ".git" ]; then
        git init
        git branch -m main
    fi
    
    # Ajouter tous les fichiers
    git add .
    
    # Commit si nécessaire
    if ! git diff --cached --quiet; then
        git commit -m "🚀 Backend Spring Boot avec microservices et IA

✨ Fonctionnalités:
- API REST complète
- Modèles de données (Product, Inventory, Sale, etc.)
- Repositories JPA
- Configuration de sécurité
- Support Docker

🏗️ Architecture:
- Spring Boot 3.x
- Spring Data JPA
- PostgreSQL
- Microservices"
    fi
    
    # Configurer le remote et pousser
    if git remote get-url origin >/dev/null 2>&1; then
        git remote set-url origin "$BACKEND_REPO_URL"
    else
        git remote add origin "$BACKEND_REPO_URL"
    fi
    
    echo "   Pushing vers: $BACKEND_REPO_URL"
    git push -u origin main
    if [ $? -eq 0 ]; then
        echo "   ✅ Backend poussé avec succès !"
    else
        echo "   ❌ Erreur lors du push du backend"
    fi
    
    cd ..
else
    echo "   ⚠️  Aucune URL fournie pour le backend"
fi

# 3. Push du frontend
echo ""
echo "3️⃣ Push du frontend..."
if [ ! -z "$FRONTEND_REPO_URL" ]; then
    cd frontend
    
    # Initialiser Git si nécessaire
    if [ ! -d ".git" ]; then
        git init
        git branch -m main
    fi
    
    # Ajouter tous les fichiers
    git add .
    
    # Commit si nécessaire
    if ! git diff --cached --quiet; then
        git commit -m "🚀 Frontend Angular 17 avec design moderne

✨ Fonctionnalités:
- Dashboard intelligent avec widgets
- Gestion des produits avec design avancé
- Inventaire en temps réel
- Ventes et commandes
- Assistant IA conversationnel
- Analytique et rapports

🏗️ Architecture:
- Angular 17
- Angular Material
- NgRx pour la gestion d'état
- PWA et responsive design
- Intégration backend complète"
    fi
    
    # Configurer le remote et pousser
    if git remote get-url origin >/dev/null 2>&1; then
        git remote set-url origin "$FRONTEND_REPO_URL"
    else
        git remote add origin "$FRONTEND_REPO_URL"
    fi
    
    echo "   Pushing vers: $FRONTEND_REPO_URL"
    git push -u origin main
    if [ $? -eq 0 ]; then
        echo "   ✅ Frontend poussé avec succès !"
    else
        echo "   ❌ Erreur lors du push du frontend"
    fi
    
    cd ..
else
    echo "   ⚠️  Aucune URL fournie pour le frontend"
fi

# 4. Push du mobile
echo ""
echo "4️⃣ Push du mobile..."
if [ ! -z "$MOBILE_REPO_URL" ]; then
    cd mobile
    
    # Initialiser Git si nécessaire
    if [ ! -d ".git" ]; then
        git init
        git branch -m main
    fi
    
    # Ajouter tous les fichiers
    git add .
    
    # Commit si nécessaire
    if ! git diff --cached --quiet; then
        git commit -m "🚀 Application mobile Flutter avec fonctionnalités IA

✨ Fonctionnalités:
- Interface utilisateur moderne
- Dashboard mobile optimisé
- Navigation intuitive
- Thème personnalisable
- Support multi-plateforme

🏗️ Architecture:
- Flutter 3.x
- Dart
- Provider pour la gestion d'état
- Design Material 3
- Intégration backend"
    fi
    
    # Configurer le remote et pousser
    if git remote get-url origin >/dev/null 2>&1; then
        git remote set-url origin "$MOBILE_REPO_URL"
    else
        git remote add origin "$MOBILE_REPO_URL"
    fi
    
    echo "   Pushing vers: $MOBILE_REPO_URL"
    git push -u origin main
    if [ $? -eq 0 ]; then
        echo "   ✅ Mobile poussé avec succès !"
    else
        echo "   ❌ Erreur lors du push du mobile"
    fi
    
    cd ..
else
    echo "   ⚠️  Aucune URL fournie pour le mobile"
fi

echo ""
echo "🎉 Processus de push terminé !"
echo "=============================="
echo ""
echo "📋 Résumé:"
echo "   ✅ Dépôt principal: $MAIN_REPO_URL"
echo "   ✅ Backend: $BACKEND_REPO_URL"
echo "   ✅ Frontend: $FRONTEND_REPO_URL"
echo "   ✅ Mobile: $MOBILE_REPO_URL"
echo ""
echo "🔗 Vos projets sont maintenant disponibles sur GitHub !"
echo "   Vous pouvez les partager et collaborer avec d'autres développeurs."
echo ""
echo "💡 Prochaines étapes:"
echo "   - Ajouter des collaborateurs si nécessaire"
echo "   - Configurer GitHub Actions pour le CI/CD"
echo "   - Ajouter des issues et projets"
echo "   - Créer des releases"
