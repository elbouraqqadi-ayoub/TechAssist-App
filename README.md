# TechAssist — Plateforme Uber-like d'Assistance Informatique

> **MVP 2024-2025** | Flutter + Spring Boot + PostgreSQL

---

## 📋 Vue d'ensemble

TechAssist met en relation des **clients** ayant des problèmes informatiques avec des **techniciens indépendants qualifiés**, en temps réel — exactement comme Uber pour l'informatique.

| Composant | Technologie |
|-----------|------------|
| Frontend | Flutter 3.x (iOS + Android) |
| Backend | Java 17+ + Spring Boot 3.2 |
| Base de données | PostgreSQL 16 |
| Authentification | JWT (JSON Web Tokens) |
| Paiement | Stripe Connect API |
| Notifications | Firebase Cloud Messaging (FCM) |
| Hébergement | Railway (backend) + Firebase (mobile) |

---

## 🚀 Lancement rapide

### Prérequis

| Outil | Version |
|-------|---------|
| Java JDK | 17+ |
| Maven | 3.9+ |
| PostgreSQL | 16+ |
| Flutter SDK | 3.16+ |
| Android Studio | Hedgehog+ |

### 1. Cloner et configurer

```bash
git clone https://github.com/votre-compte/techassist-mvp.git
cd techassist-mvp
```

### 2. Base de données PostgreSQL

```bash
psql -U postgres
```

```sql
CREATE DATABASE techassist_db;
CREATE USER techassist_user WITH ENCRYPTED PASSWORD 'votre_mot_de_passe';
GRANT ALL PRIVILEGES ON DATABASE techassist_db TO techassist_user;
\q
```

Appliquer le schéma SQL :
```bash
psql -U techassist_user -d techassist_db -f docs/schema.sql
```

### 3. Configuration backend

Modifier `backend/src/main/resources/application.properties` :
```properties
spring.datasource.url=jdbc:postgresql://localhost:5432/techassist_db
spring.datasource.username=techassist_user
spring.datasource.password=votre_mot_de_passe
app.jwt.secret=VOTRE_CLE_SECRETE_256_BITS  # openssl rand -base64 64
stripe.secret-key=sk_test_VOTRE_CLE_STRIPE
```

Placer le fichier `firebase-service-account.json` dans `backend/src/main/resources/`.

### 4. Lancer le backend

```bash
cd backend
mvn spring-boot:run
```

✅ Swagger UI : http://localhost:8080/swagger-ui.html

### 5. Configurer et lancer Flutter

```bash
cd frontend
flutter pub get
```

Modifier `lib/core/api/api_client.dart` :
```dart
// Émulateur Android
static const String baseUrl = 'http://10.0.2.2:8080/api';
// Appareil physique (remplacer par votre IP)
static const String baseUrl = 'http://192.168.1.X:8080/api';
```

```bash
flutter run
```

---

## 👥 Comptes de test

Après lancement, ces comptes sont disponibles :

| Rôle | Email | Mot de passe |
|------|-------|-------------|
| Admin | admin@techassist.ma | Admin@2024 |
| Technicien | karim.benali@techassist.ma | Admin@2024 |
| Client | Créer via l'app | — |

---

## 📱 Fonctionnalités par rôle

### CLIENT
- ✅ Inscription / Connexion
- ✅ Créer une demande (catégorie, description, adresse, urgence)
- ✅ Suivre le statut en temps réel
- ✅ Confirmer la réalisation
- ✅ Évaluer le technicien (1-5 étoiles)
- ✅ Historique des interventions

### TECHNICIEN
- ✅ Recevoir les notifications de nouvelles demandes
- ✅ Accepter / refuser une demande
- ✅ Démarrer et déclarer la fin d'une intervention
- ✅ Consulter ses statistiques

### ADMIN
- ✅ Tableau de bord KPIs (demandes, CA, satisfaction)
- ✅ Gérer les techniciens (CRUD)
- ✅ Lister tous les clients

---

## 🗄️ Architecture

```
┌─────────────────┐   HTTPS/REST   ┌─────────────────┐
│  Flutter App    │ ◄────────────► │  Spring Boot API │
│  (iOS/Android)  │                │  (Railway)       │
└────────┬────────┘                └────────┬────────┘
         │ FCM Push                          │ JPA/JDBC
┌────────▼────────┐                ┌────────▼────────┐
│  Firebase FCM   │                │  PostgreSQL 16  │
└─────────────────┘                └────────┬────────┘
                                            │ Webhooks
                                   ┌────────▼────────┐
                                   │   Stripe API    │
                                   └─────────────────┘
```

---

## 🔗 API Endpoints principaux

| Méthode | Endpoint | Rôle |
|---------|----------|------|
| POST | `/api/auth/register` | Public |
| POST | `/api/auth/login` | Public |
| POST | `/api/demandes` | CLIENT |
| PATCH | `/api/demandes/{id}/accepter` | TECHNICIEN |
| PATCH | `/api/demandes/{id}/confirmer` | CLIENT |
| POST | `/api/demandes/{id}/evaluation` | CLIENT |
| GET | `/api/admin/dashboard` | ADMIN |

Documentation complète : **Swagger UI** `/swagger-ui.html`

---

## 🚢 Déploiement Production

### Backend (Railway)
1. Créer un compte sur [railway.app](https://railway.app)
2. New Project > Deploy from GitHub (dossier `backend/`)
3. Ajouter une base PostgreSQL via Railway
4. Configurer les variables d'environnement JWT, Stripe, Firebase

### App Mobile
```bash
flutter build apk --release
# Fichier : build/app/outputs/flutter-apk/app-release.apk
```

---

## 🔒 Sécurité

| Mesure | Implémentation |
|--------|---------------|
| Authentification | JWT HS256, expiration 24h |
| Mots de passe | BCrypt (cost=12) |
| Autorisation | RBAC via Spring Security |
| HTTPS | TLS 1.3 en production |
| Validation | Bean Validation + Dart validators |
| Rate Limiting | 100 req/min par IP |

---

## 📁 Structure du projet

```
techassist/
├── backend/                    # Spring Boot
│   ├── src/main/java/com/techassist/
│   │   ├── config/             # Security, WebSocket, Stripe, Firebase
│   │   ├── controller/         # REST Controllers
│   │   ├── service/            # Business logic
│   │   ├── repository/         # Spring Data JPA
│   │   ├── model/              # JPA Entities
│   │   ├── dto/                # Request/Response DTOs
│   │   └── security/           # JWT Filter, UserDetailsService
│   └── pom.xml
├── frontend/                   # Flutter
│   └── lib/
│       ├── core/               # API client, Theme, Utils
│       ├── features/           # Auth, Demande, Admin, Technicien
│       └── shared/             # Models, Widgets
└── docs/
    ├── schema.sql              # Schéma PostgreSQL complet
    └── README.md
```

---

*TechAssist MVP — 2024-2025*
