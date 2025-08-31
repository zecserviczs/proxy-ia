# 🚀 Guide Rapide - Configuration GitHub

## 📋 Vue d'ensemble

Ce guide vous aide à créer et configurer les 3 dépôts GitHub pour votre projet **Architecture Commerce Proxi-IA**.

## 🎯 Dépôts à créer

### 1️⃣ **Dépôt Principal** - `architecture-commerce-proxi-ia`
- **Description:** Plateforme e-commerce avancée avec IA intégrée
- **Contenu:** Projet complet avec tous les composants
- **URL:** `https://github.com/votre-username/architecture-commerce-proxi-ia`

### 2️⃣ **Dépôt Backend** - `commerce-proxi-ia-backend`
- **Description:** Backend Spring Boot avec microservices et IA
- **Contenu:** Code Java, API REST, base de données
- **URL:** `https://github.com/votre-username/commerce-proxi-ia-backend`

### 3️⃣ **Dépôt Frontend** - `commerce-proxi-ia-frontend`
- **Description:** Frontend Angular 17 avec design moderne
- **Contenu:** Application web, composants, styles
- **URL:** `https://github.com/votre-username/commerce-proxi-ia-frontend`

### 4️⃣ **Dépôt Mobile** - `commerce-proxi-ia-mobile`
- **Description:** Application mobile Flutter avec fonctionnalités IA
- **Contenu:** Code Dart, interface mobile, thèmes
- **URL:** `https://github.com/votre-username/commerce-proxi-ia-mobile`

## 🚀 Démarrage Rapide

### Option 1: Scripts automatiques (Recommandé)

```bash
# 1. Configuration initiale
./scripts/setup-github.sh

# 2. Push automatique vers GitHub
./scripts/push-to-github.sh
```

### Option 2: Configuration manuelle

```bash
# 1. Créer les dépôts sur GitHub.com
# 2. Configurer le dépôt principal
git remote add origin https://github.com/votre-username/architecture-commerce-proxi-ia.git
git push -u origin main

# 3. Configurer le backend
cd backend
git init
git add .
git commit -m "🚀 Backend Spring Boot avec IA"
git remote add origin https://github.com/votre-username/commerce-proxi-ia-backend.git
git push -u origin main

# 4. Configurer le frontend
cd ../frontend
git init
git add .
git commit -m "🚀 Frontend Angular 17 moderne"
git remote add origin https://github.com/votre-username/commerce-proxi-ia-frontend.git
git push -u origin main

# 5. Configurer le mobile
cd ../mobile
git init
git add .
git commit -m "🚀 Application mobile Flutter avec IA"
git remote add origin https://github.com/votre-username/commerce-proxi-ia-mobile.git
git push -u origin main
```

## 📝 Étapes détaillées

### Étape 1: Créer les dépôts sur GitHub

1. **Allez sur [github.com/new](https://github.com/new)**
2. **Pour chaque dépôt:**
   - Choisissez votre nom d'utilisateur
   - Entrez le nom du dépôt
   - Ajoutez une description
   - Choisissez Public ou Privé
   - **Ne pas** initialiser avec README (nous l'avons déjà)

### Étape 2: Configurer Git localement

```bash
# Configuration globale (si pas déjà fait)
git config --global user.name "Votre Nom"
git config --global user.email "votre-email@example.com"
```

### Étape 3: Pousser le code

Utilisez les scripts automatiques ou suivez les commandes manuelles ci-dessus.

## 🔧 Configuration avancée

### GitHub Actions (CI/CD)

Après avoir poussé le code, vous pouvez configurer GitHub Actions pour :

- **Backend:** Tests automatiques, build Docker
- **Frontend:** Tests unitaires, build de production
- **Mobile:** Tests Flutter, build APK/IPA

### Collaborateurs

1. Allez dans les paramètres de chaque dépôt
2. Section "Collaborators and teams"
3. Ajoutez les développeurs de votre équipe

### Issues et Projects

- Créez des templates d'issues
- Configurez des projets pour organiser le travail
- Utilisez des labels et milestones

## 📚 Ressources utiles

- [GitHub Guides](https://guides.github.com/)
- [Git Cheat Sheet](https://education.github.com/git-cheat-sheet-education.pdf)
- [GitHub CLI](https://cli.github.com/) - Interface en ligne de commande
- [GitHub Desktop](https://desktop.github.com/) - Interface graphique

## 🆘 Dépannage

### Erreur: "Repository not found"
- Vérifiez que le dépôt existe sur GitHub
- Vérifiez l'URL du remote
- Vérifiez vos permissions sur le dépôt

### Erreur: "Authentication failed"
- Vérifiez vos identifiants GitHub
- Utilisez un token d'accès personnel si nécessaire
- Configurez SSH si vous préférez

### Erreur: "Branch main not found"
- Vérifiez que la branche principale s'appelle `main`
- Si c'est `master`, renommez-la : `git branch -m master main`

## 🎉 Félicitations !

Une fois terminé, vous aurez :
- ✅ 4 dépôts GitHub bien organisés
- ✅ Code source versionné et sécurisé
- ✅ Possibilité de collaboration en équipe
- ✅ Base pour le CI/CD et le déploiement

---

**💡 Conseil:** Commencez par le script automatique, c'est plus simple et moins d'erreurs !
