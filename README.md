# 💰 Gestion Dépenses

<p align="center">
  <img src="assets/icon/icon.png" width="120" alt="Icône de l'application">
</p>

Application mobile Flutter de gestion de dépenses personnelles, avec suivi de budget, statistiques visuelles, dépenses récurrentes et export PDF. Toutes les données sont stockées localement via SQLite — aucune connexion internet requise. Fonctionne sur Android, iOS et dans le navigateur.

## 📱 Fonctionnalités

- **Gestion complète des dépenses** : ajouter, modifier, supprimer, consulter
- **Recherche** et **filtrage par catégorie**
- **10 catégories prédéfinies** (Nourriture, Transport, Maison, Études, Internet, Factures, Loisirs, Santé, Vêtements, Autres)
- **Saisie rapide** avec pavé numérique intégré, catégories en tuiles et dates « Aujourd'hui / Hier »
- **Analyses visuelles** : anneau de répartition par catégorie, courbe d'évolution sur 6 mois et classement des catégories
- **Budget mensuel** avec jauge circulaire et alertes (80% et dépassement)
- **Charges fixes** (loyer, abonnements) générées automatiquement chaque mois
- **Export PDF** détaillé (mois en cours ou historique complet)
- **Mode sombre** et **choix de devise** (FCFA, €, $)
- **Onboarding** au premier lancement
- **Sauvegarde 100% locale** via SQLite — aucune donnée envoyée en ligne

## 🛠️ Stack technique

| Composant | Technologie |
|---|---|
| Framework | Flutter (Dart) |
| Base de données | SQLite (`sqflite`, et `sqflite_common_ffi_web` dans le navigateur) |
| Gestion d'état | `provider` |
| Graphiques | `fl_chart` |
| Export PDF | `pdf` + `printing` |
| Préférences | `shared_preferences` |
| Dates et traduction | `intl` + `flutter_localizations` |

## 📂 Structure du projet

```
lib/
├── main.dart
├── models/              # Expense, RecurringExpense
├── database/            # DatabaseHelper (SQLite)
├── providers/           # ExpenseProvider, SettingsProvider, RecurringProvider
├── screens/              # Écrans (accueil, ajout, stats, paramètres, récurrentes, onboarding)
├── widgets/              # Composants réutilisables (lignes de dépense, cartes, dialogues)
├── theme/                # Thèmes clair et sombre, palette « Émeraude & nuit »
└── utils/                # Constantes (catégories et leurs couleurs), export PDF
```

## 🗄️ Base de données

**Table `expenses`**

| Champ | Type |
|---|---|
| id | INTEGER (PK) |
| description | TEXT |
| amount | REAL |
| category | TEXT |
| date | TEXT |

**Table `budgets`** — budget mensuel global ou par catégorie
**Table `recurring_expenses`** — dépenses générées automatiquement chaque mois

## 🚀 Installation

```bash
git clone https://github.com/ouattaraulrich/gestion-depenses-flutter.git
cd gestion-depenses-flutter
flutter pub get
flutter run
```

### Prérequis
- Flutter SDK installé ([guide officiel](https://docs.flutter.dev/get-started/install))
- Un émulateur Android/iOS ou un appareil physique connecté

### Lancer dans le navigateur

L'application fonctionne aussi dans Chrome. Les données y sont gardées dans le stockage du navigateur.

```bash
flutter run -d chrome
```


## 📸 Captures d'écran

**Accueil** — synthèse du mois, jauge de budget, catégories et transactions groupées par jour

<p align="center">
  <img src="screenshots/accueil.png" width="250" alt="Accueil : total du mois, jauge de budget à 87 %, catégories et dépenses du jour">
  <img src="screenshots/accueil_sombre.png" width="250" alt="Accueil en thème sombre">
  <img src="screenshots/accueil_sombre_suite.png" width="250" alt="Historique des transactions groupées par jour, avec les charges fixes marquées « Auto »">
</p>

**Saisie d'une dépense** — pavé numérique intégré, catégories en tuiles, date en un geste

<p align="center">
  <img src="screenshots/ajout.png" width="250" alt="Modification d'une dépense : montant, catégorie et date">
  <img src="screenshots/ajout_sombre.png" width="250" alt="Nouvelle dépense en thème sombre">
  <img src="screenshots/onboarding.png" width="250" alt="Écran de bienvenue au premier lancement">
</p>

**Analyses** — répartition par catégorie, évolution sur 6 mois et classement

<p align="center">
  <img src="screenshots/statistiques.png" width="250" alt="Analyses : total du mois, nombre de dépenses, moyenne par jour et répartition">
  <img src="screenshots/statistiques_suite.png" width="250" alt="Courbe d'évolution sur 6 mois et classement des catégories">
  <img src="screenshots/statistiques_sombre.png" width="250" alt="Analyses en thème sombre">
</p>

**Charges fixes et réglages**

<p align="center">
  <img src="screenshots/recurrentes.png" width="250" alt="Charges fixes : total prélevé chaque mois et prochaine échéance">
  <img src="screenshots/recurrentes_sombre.png" width="250" alt="Charges fixes en thème sombre">
  <img src="screenshots/reglages_sombre.png" width="250" alt="Réglages : budget, export PDF, mode sombre et devise">
</p>


## 📄 Licence

Projet personnel made by Marvin à but éducatif et de démonstration.