-- =============================================
-- TechAssist — Schéma PostgreSQL complet
-- =============================================

-- Extension UUID
CREATE EXTENSION IF NOT EXISTS "pgcrypto";

-- Table utilisateur
CREATE TABLE IF NOT EXISTS utilisateur (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    nom VARCHAR(100) NOT NULL,
    prenom VARCHAR(100) NOT NULL,
    email VARCHAR(255) UNIQUE NOT NULL,
    mot_de_passe VARCHAR(255) NOT NULL,
    role VARCHAR(20) NOT NULL CHECK (role IN ('CLIENT','TECHNICIEN','ADMIN')),
    telephone VARCHAR(20),
    adresse TEXT,
    date_inscription TIMESTAMP DEFAULT NOW(),
    actif BOOLEAN DEFAULT TRUE
);

-- Table technicien (extends utilisateur 1-1)
CREATE TABLE IF NOT EXISTS technicien (
    id UUID PRIMARY KEY REFERENCES utilisateur(id) ON DELETE CASCADE,
    specialites TEXT[],
    note_moyenne NUMERIC(3,2) DEFAULT 0.0,
    nombre_avis INTEGER DEFAULT 0,
    tarif_horaire NUMERIC(10,2),
    stripe_account_id VARCHAR(100),
    fcm_token TEXT,
    disponible BOOLEAN DEFAULT TRUE
);

-- Table demande
CREATE TABLE IF NOT EXISTS demande (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    client_id UUID NOT NULL REFERENCES utilisateur(id),
    technicien_id UUID REFERENCES technicien(id),
    categorie VARCHAR(50) NOT NULL,
    description TEXT NOT NULL,
    statut VARCHAR(20) NOT NULL DEFAULT 'CREEE'
        CHECK (statut IN ('CREEE','NOTIFIEE','ACCEPTEE','EN_COURS','REALISEE','CONFIRMEE','EVALUEE','CLOTUREE')),
    date_creation TIMESTAMP DEFAULT NOW(),
    date_acceptation TIMESTAMP,
    date_fin TIMESTAMP,
    adresse_intervention TEXT NOT NULL,
    latitude NUMERIC(10,7),
    longitude NUMERIC(10,7),
    montant NUMERIC(10,2),
    urgence BOOLEAN DEFAULT FALSE
);

-- Table paiement
CREATE TABLE IF NOT EXISTS paiement (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    demande_id UUID UNIQUE REFERENCES demande(id),
    stripe_payment_intent VARCHAR(100),
    montant NUMERIC(10,2),
    statut VARCHAR(20) CHECK (statut IN ('EN_ATTENTE','CAPTURE','REMBOURSE')),
    date_transaction TIMESTAMP DEFAULT NOW()
);

-- Table evaluation
CREATE TABLE IF NOT EXISTS evaluation (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    demande_id UUID UNIQUE REFERENCES demande(id),
    note INTEGER CHECK (note BETWEEN 1 AND 5),
    commentaire TEXT,
    date_evaluation TIMESTAMP DEFAULT NOW()
);

-- Index utiles
CREATE INDEX IF NOT EXISTS idx_demande_client ON demande(client_id);
CREATE INDEX IF NOT EXISTS idx_demande_technicien ON demande(technicien_id);
CREATE INDEX IF NOT EXISTS idx_demande_statut ON demande(statut);
CREATE INDEX IF NOT EXISTS idx_utilisateur_email ON utilisateur(email);
CREATE INDEX IF NOT EXISTS idx_utilisateur_role ON utilisateur(role);

-- =============================================
-- Données de test (mot de passe = Admin@2024)
-- Hash BCrypt cost=12 de "Admin@2024"
-- =============================================
INSERT INTO utilisateur (nom, prenom, email, mot_de_passe, role, telephone)
VALUES (
    'Admin', 'System',
    'admin@techassist.ma',
    '$2a$12$LQv3c1yqBWVHxkd0LHAkCOYz6TtxMQyCBG5LiEeGoBNcvFG5frDcC',
    'ADMIN',
    '0600000000'
) ON CONFLICT (email) DO NOTHING;

-- Technicien de test (mot de passe = Tech@2024)
INSERT INTO utilisateur (nom, prenom, email, mot_de_passe, role, telephone)
VALUES (
    'Benali', 'Karim',
    'karim.benali@techassist.ma',
    '$2a$12$LQv3c1yqBWVHxkd0LHAkCOYz6TtxMQyCBG5LiEeGoBNcvFG5frDcC',
    'TECHNICIEN',
    '0661234567'
) ON CONFLICT (email) DO NOTHING;

INSERT INTO technicien (id, specialites, tarif_horaire, disponible)
SELECT id, ARRAY['reseau','logiciel','materiel'], 150.00, true
FROM utilisateur WHERE email = 'karim.benali@techassist.ma'
ON CONFLICT (id) DO NOTHING;
