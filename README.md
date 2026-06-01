# SmartSpend - Gestionnaire de Budget Intelligent avec IA

SmartSpend est une application de gestion de budget personnelle avec classification automatique des transactions par intelligence artificielle. L'application permet de suivre les dépenses et revenus, définir des budgets par catégorie, et recevoir des alertes en cas de dépassement.

## 🏗️ Architecture

L'application est divisée en deux parties :

- **Backend** : API REST en Python avec Flask
- **Frontend** : Application mobile/web en Flutter

## 📋 Prérequis

- Python 3.8+
- Flutter SDK 3.0+
- SQLite (inclus avec Python)

## 🚀 Installation

### Backend

1. Naviguer vers le dossier backend :
```bash
cd smartspend_backend
```

2. Créer un environnement virtuel :
```bash
python -m venv venv
source venv/bin/activate  # Sur Windows : venv\Scripts\activate
```

3. Installer les dépendances :
```bash
pip install -r requirements.txt
```

4. Entraîner le modèle ML (optionnel mais recommandé) :
```bash
python ml/train.py
```

5. Lancer le serveur :
```bash
python app.py
```

Le serveur démarrera sur `http://0.0.0.0:5000`

### Frontend

1. Naviguer vers le dossier frontend :
```bash
cd SmartSpend_Frontend
```

2. Installer les dépendances :
```bash
flutter pub get
```

3. Configurer l'URL du backend dans `lib/core/constants/app_constants.dart` :
```dart
static const String baseUrl = 'http://VOTRE_IP_LOCALE:5000';
```

4. Lancer l'application :
```bash
flutter run
```

Pour le web :
```bash
flutter run -d chrome
```

## 🎯 Fonctionnalités

### Authentification
- Inscription et connexion des utilisateurs
- Gestion des tokens JWT
- Session persistante

### Transactions
- Ajout de dépenses et revenus
- Classification automatique par IA (TF-IDF + Naive Bayes)
- Modification et suppression de transactions
- Filtrage par catégorie et mois

### Budget
- Définition d'un budget global mensuel
- Budgets par catégorie
- Suivi en temps réel des dépenses
- Alertes visuelles et notifications :
  - ⚠️ Orange : 80% du budget consommé
  - 🚨 Rouge : Budget dépassé
  - 💰 Vert : Budget global dépassé

### Statistiques
- Résumé mensuel (revenus, dépenses, solde)
- Graphique circulaire des dépenses par catégorie
- Graphique linéaire des dépenses sur 6 mois
- Comparaison Budget vs Dépenses

### Notifications
- Alertes en temps réel via SnackBar
- Écran de notifications avec historique
- Badge de notification non lues

## 📁 Structure du Projet

```
smartspend_flutter_final/
├── smartspend_backend/          # API Flask
│   ├── app.py                   # Point d'entrée
│   ├── config.py                # Configuration
│   ├── extensions.py           # Extensions Flask
│   ├── requirements.txt         # Dépendances Python
│   ├── models/                  # Modèles de données
│   │   ├── user.py
│   │   ├── transaction.py
│   │   └── budget.py
│   ├── routes/                  # Routes API
│   │   ├── auth_routes.py
│   │   ├── transaction_routes.py
│   │   ├── budget_routes.py
│   │   └── stats_routes.py
│   └── ml/                      # Machine Learning
│       ├── classifier.py       # Classificateur
│       ├── dataset.py           # Dataset d'entraînement
│       └── train.py             # Script d'entraînement
│
└── SmartSpend_Frontend/         # Application Flutter
    ├── lib/
    │   ├── main.dart            # Point d'entrée
    │   ├── core/                # Constantes et thème
    │   │   └── constants/
    │   │       ├── app_constants.dart
    │   │       └── app_theme.dart
    │   ├── models/              # Modèles de données
    │   │   ├── user_model.dart
    │   │   ├── transaction_model.dart
    │   │   └── budget_model.dart
    │   ├── providers/           # State Management (Riverpod)
    │   │   ├── auth_provider.dart
    │   │   ├── transaction_provider.dart
    │   │   ├── budget_provider.dart
    │   │   ├── stats_provider.dart
    │   │   └── notification_provider.dart
    │   ├── services/            # Services
    │   │   ├── api_service.dart
    │   │   ├── storage_service.dart
    │   │   └── notification_service.dart
    │   ├── screens/             # Écrans
    │   │   ├── auth/
    │   │   │   ├── login_screen.dart
    │   │   │   └── register_screen.dart
    │   │   ├── dashboard/
    │   │   │   └── dashboard_screen.dart
    │   │   ├── transactions/
    │   │   │   ├── transactions_screen.dart
    │   │   │   ├── add_transaction_screen.dart
    │   │   │   └── edit_transaction_screen.dart
    │   │   ├── budget/
    │   │   │   └── budget_screen.dart
    │   │   ├── notifications/
    │   │   │   └── notifications_screen.dart
    │   │   ├── profile/
    │   │   │   └── profile_screen.dart
    │   │   └── main_navigation_screen.dart
    │   └── widgets/             # Widgets réutilisables
    │       ├── custom_text_field.dart
    │       ├── transaction_card.dart
    │       └── budget_progress_card.dart
    └── pubspec.yaml             # Dépendances Flutter
```

## 🔧 Technologies

### Backend
- **Flask** : Framework web
- **Flask-SQLAlchemy** : ORM pour SQLite
- **Flask-JWT-Extended** : Authentification JWT
- **Flask-Bcrypt** : Hachage des mots de passe
- **Flask-CORS** : Gestion CORS
- **scikit-learn** : Machine Learning
- **pandas** : Manipulation de données
- **joblib** : Sauvegarde du modèle ML

### Frontend
- **Flutter** : Framework UI
- **Riverpod** : State Management
- **GoRouter** : Navigation
- **Dio** : Client HTTP
- **SharedPreferences** : Stockage local
- **fl_chart** : Graphiques
- **flutter_local_notifications** : Notifications push

## 🤖 Intelligence Artificielle

Le système de classification utilise :
- **TF-IDF Vectorizer** : Transformation du texte en vecteurs
- **Naive Bayes** : Algorithme de classification
- **Dataset** : 500+ transactions étiquetées en 8 catégories
- **Fallback** : Règles de mots-clés si le modèle n'est pas disponible

Catégories supportées :
- Alimentation
- Transport
- Santé
- Loisirs
- Logement
- Vêtements
- Éducation
- Divers

## 📊 API Endpoints

### Authentification
- `POST /auth/register` - Inscription
- `POST /auth/login` - Connexion
- `POST /auth/refresh` - Rafraîchir le token
- `GET /auth/me` - Informations utilisateur

### Transactions
- `GET /transactions/` - Lister les transactions
- `POST /transactions/` - Ajouter une transaction
- `PUT /transactions/<id>` - Modifier une transaction
- `DELETE /transactions/<id>` - Supprimer une transaction
- `POST /transactions/classify` - Classifier un libellé

### Budget
- `GET /budget/` - Obtenir le budget
- `POST /budget/` - Définir le budget global
- `POST /budget/categories` - Définir les budgets par catégorie
- `PUT /budget/categories/<id>` - Modifier un budget catégorie
- `POST /budget/check` - Vérifier le dépassement
- `GET /budget/status` - État du budget

### Statistiques
- `GET /stats/summary` - Résumé mensuel
- `GET /stats/by-category` - Dépenses par catégorie
- `GET /stats/monthly` - Dépenses mensuelles

## 🔐 Sécurité

- Mots de passe hachés avec Bcrypt
- Tokens JWT avec expiration
- Validation des entrées
- Protection CORS

## 📝 Notes

- L'application utilise SQLite pour la base de données (fichier `smartspend.db`)
- Le modèle ML est sauvegardé dans `ml/models/classifier.pkl`
- Les tokens sont stockés localement avec SharedPreferences
- Les notifications push ne fonctionnent que sur mobile (pas sur web)

## 🤝 Contribution

Ce projet est un projet de démonstration pour la gestion de budget avec IA.

## 📄 Licence

Projet académique - Tous droits réservés.
