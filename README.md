# 📊 StatsMonitor

<div align="center">

![StatsMonitor Icon](screenshots/dashboard.png)

**Application native macOS de surveillance système en temps réel**

[![Swift](https://img.shields.io/badge/Swift-6.0-orange.svg)](https://swift.org)
[![Platform](https://img.shields.io/badge/Platform-macOS%2013.5+-blue.svg)](https://www.apple.com/macos)
[![License](https://img.shields.io/badge/License-MIT-green.svg)](LICENSE)

[Télécharger](https://github.com/JulianKerignard/StatsMonitor_MacOS/releases) • [Signaler un Bug](https://github.com/JulianKerignard/StatsMonitor_MacOS/issues)

</div>

---

## ✨ Fonctionnalités

### 🎯 Surveillance en Temps Réel
- **CPU** : Utilisation globale et par cœur (jusqu'à 14 cœurs)
- **Mémoire** : RAM détaillée (App Memory, Wired, Compressed, Cached, Free)
- **Disque** : I/O et applications les plus volumineuses
- **Réseau** : Upload/Download en temps réel

### 📈 Graphiques Historiques
- Historique de **60 secondes** pour chaque métrique
- Graphiques interactifs avec SwiftUI Charts
- Visualisation claire des tendances

### 🔝 Top Processus
- **Top 5 des processus** par CPU ou mémoire
- Icônes des applications en temps réel
- Filtrage intelligent (ignore les processus inactifs)

### 🎨 Interface Moderne
- Interface sombre élégante
- Indicateurs colorés (🟢 Vert / 🟡 Jaune / 🔴 Rouge)
- Intégration dans la barre de menu macOS
- Tableau de bord détaillé

### 🔔 Notifications
- Seuils personnalisables pour CPU, RAM, Disque
- Alertes système natives macOS
- États d'alerte intelligents

---

## 📸 Captures d'Écran

### Menu Bar - Vue CPU
![Menu Bar CPU](screenshots/dashboard.png)

### Menu Bar - Vue RAM
![Menu Bar RAM](screenshots/menubar.png)

### Dashboard - Détails CPU & Processus
![Dashboard CPU](screenshots/processes.png)

### Dashboard - Stockage & Applications
![Dashboard Disk](screenshots/preferences.png)

---

## 🚀 Installation

### Option 1 : Télécharger le Build (Recommandé)

1. Téléchargez la dernière version depuis [Releases](https://github.com/JulianKerignard/StatsMonitor_MacOS/releases)
2. Décompressez le fichier `.zip`
3. Déplacez `StatsMonitor.app` dans le dossier **Applications**
4. **Premier lancement** : Clic-droit → Ouvrir (pour contourner la sécurité macOS)

> ⚠️ **Note** : L'app n'est pas signée Apple Developer, vous devrez autoriser son exécution dans Préférences Système → Sécurité

### Option 2 : Compiler depuis les Sources

```bash
# Cloner le dépôt
git clone https://github.com/JulianKerignard/StatsMonitor_MacOS.git
cd StatsMonitor_MacOS/StatsMonitor

# Ouvrir dans Xcode
open StatsMonitor.xcodeproj

# Compiler et lancer (⌘R)
```

**Prérequis** :
- macOS 13.5 ou supérieur
- Xcode 15.0 ou supérieur
- Swift 6.0

---

## 🎛️ Utilisation

### Lancement
1. Lancez **StatsMonitor.app**
2. L'icône apparaît dans la **barre de menu** macOS
3. Cliquez sur l'icône pour voir les statistiques

### Navigation
- **Menu Bar** : Cliquez sur l'icône pour le menu contextuel
- **Dashboard** : Cliquez sur "Dashboard" pour la vue détaillée
- **Onglets** : CPU, RAM, Disk, Net pour basculer entre les métriques
- **Actualiser** : Bouton pour forcer une mise à jour

### Préférences
- **Seuils de notification** : CPU, Mémoire, Disque personnalisables
- **Lancer au démarrage** : Option pour démarrer automatiquement
- **À propos** : Informations sur l'application

---

## 🏗️ Architecture Technique

### Stack Technologique
- **Swift 6.0** avec concurrence stricte
- **SwiftUI** pour l'interface utilisateur
- **SwiftUI Charts** pour les graphiques
- **Darwin APIs** (`proc_pidinfo`, `proc_listallpids`) pour les processus
- **Actor-based architecture** pour la sécurité thread-safe

### Composants Principaux

```
StatsMonitor/
├── Models/              # Structures de données (SystemStats, CPUStats, etc.)
├── Services/            # Services de monitoring
│   ├── SystemMonitor    # Coordinateur principal
│   ├── ProcessMonitor   # Scan des processus (Actor)
│   ├── CPUMonitor       # Surveillance CPU
│   ├── MemoryMonitor    # Surveillance RAM
│   ├── DiskMonitor      # Surveillance disque
│   └── NetworkMonitor   # Surveillance réseau
├── Views/               # Vues SwiftUI
│   ├── MainWindowView   # Dashboard principal
│   ├── MenuBarView      # Menu contextuel
│   └── Components/      # Composants réutilisables
└── Utilities/           # Helpers et constantes
```

### Optimisations
- **Cache LRU** pour les icônes d'apps (150 entrées, expiration 5 min)
- **Cache de snapshots** processus (200 entrées, expiration 5 min)
- **Filtrage intelligent** (ignore processus < 0.1% CPU et < 10 MB RAM)
- **Throttling** des mises à jour UI pour éviter la surcharge
- **Queue background** pour les appels système

---

## ⚠️ Limitations

### App Sandbox Désactivé
L'application **désactive le sandbox** macOS pour accéder aux informations des processus via `proc_pidinfo`. 

**Conséquences** :
- ✅ Accès complet aux processus système
- ❌ Ne peut pas être distribué sur le **Mac App Store**
- ⚠️ Requiert l'autorisation de l'utilisateur au premier lancement

### Permissions Requises
- Accès aux informations système
- Notifications (optionnel)

---

## 🐛 Problèmes Connus

### Swift 6 Warnings
Des warnings `nonisolated(unsafe)` apparaissent lors de la compilation. Ces warnings sont **bénins** et liés à l'inférence d'isolation actor de Swift 6. L'application fonctionne correctement.

### Compatibilité
- Testé sur **macOS Sequoia (15.0)**
- Compatible macOS 13.5+
- Processeurs Apple Silicon et Intel

---

## 🤝 Contribution

Les contributions sont les bienvenues ! 

1. Fork le projet
2. Créez une branche (`git checkout -b feature/AmazingFeature`)
3. Committez vos changements (`git commit -m 'Add: AmazingFeature'`)
4. Push vers la branche (`git push origin feature/AmazingFeature`)
5. Ouvrez une Pull Request

---

## 📝 Roadmap

- [ ] Signature Apple Developer (notarisation)
- [ ] Export CSV des statistiques
- [ ] Widgets pour le centre de notifications
- [ ] Thème clair/sombre personnalisable
- [ ] Support de plusieurs langues
- [ ] Historique longue durée (> 60s)

---

## 📄 Licence

Ce projet est sous licence **MIT**. Voir le fichier [LICENSE](LICENSE) pour plus de détails.

---

## 👨‍💻 Auteur

**Julian Kerignard**

- GitHub: [@JulianKerignard](https://github.com/JulianKerignard)

---

## 🙏 Remerciements

- SwiftUI et Swift Charts pour le framework UI
- Communauté Swift pour les ressources
- Built with [Claude Code](https://claude.com/claude-code)

---

<div align="center">

**Si ce projet vous a été utile, n'hésitez pas à lui donner une ⭐️ !**

</div>
