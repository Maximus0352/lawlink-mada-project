-- ============================================================
--  LawLink Mada – schema.sql
--  Base de données : MySQL 8.0+
--  Encodage        : utf8mb4
-- ============================================================

CREATE DATABASE IF NOT EXISTS lawlink_mada
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

USE lawlink_mada;

-- ============================================================
-- 1. CLIENTS
-- ============================================================
CREATE TABLE clients (
    id            INT          NOT NULL AUTO_INCREMENT,
    nom           VARCHAR(100) NOT NULL,
    prenom        VARCHAR(100) NOT NULL,
    email         VARCHAR(150) NOT NULL UNIQUE,
    mot_de_passe  VARCHAR(255) NOT NULL,
    telephone     VARCHAR(20)  DEFAULT NULL,
    adresse       VARCHAR(255) DEFAULT NULL,
    created_at    DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,

    PRIMARY KEY (id)
);

-- ============================================================
-- 2. AVOCATS
-- ============================================================
CREATE TABLE avocats (
    id                  INT              NOT NULL AUTO_INCREMENT,
    nom                 VARCHAR(100)     NOT NULL,
    prenom              VARCHAR(100)     NOT NULL,
    email               VARCHAR(150)     NOT NULL UNIQUE,
    mot_de_passe        VARCHAR(255)     NOT NULL,
    specialite          VARCHAR(100)     NOT NULL,
    localisation        VARCHAR(150)     NOT NULL,
    annees_experience   INT              NOT NULL DEFAULT 0,
    numero_barre        VARCHAR(50)      NOT NULL UNIQUE,
    est_verifie         TINYINT(1)       NOT NULL DEFAULT 0,
    description         TEXT             DEFAULT NULL,
    score_pertinence    FLOAT            NOT NULL DEFAULT 0,
    created_at          DATETIME         NOT NULL DEFAULT CURRENT_TIMESTAMP,

    PRIMARY KEY (id)
);

-- ============================================================
-- 3. ADMINISTRATEURS
-- ============================================================
CREATE TABLE administrateurs (
    id            INT          NOT NULL AUTO_INCREMENT,
    nom           VARCHAR(100) NOT NULL,
    prenom        VARCHAR(100) NOT NULL,
    email         VARCHAR(150) NOT NULL UNIQUE,
    mot_de_passe  VARCHAR(255) NOT NULL,
    created_at    DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,

    PRIMARY KEY (id)
);

-- ============================================================
-- 4. DEMANDES
-- ============================================================
CREATE TABLE demandes (
    id          INT          NOT NULL AUTO_INCREMENT,
    client_id   INT          NOT NULL,
    avocat_id   INT          NOT NULL,
    objet       VARCHAR(200) NOT NULL,
    message     TEXT         NOT NULL,
    statut      ENUM(
                  'envoyee',
                  'recue',
                  'acceptee',
                  'refusee',
                  'en_cours',
                  'terminee'
                )            NOT NULL DEFAULT 'envoyee',
    date_envoi  DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    date_maj    DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,

    PRIMARY KEY (id),
    FOREIGN KEY (client_id) REFERENCES clients(id)  ON DELETE CASCADE,
    FOREIGN KEY (avocat_id) REFERENCES avocats(id)  ON DELETE CASCADE
);

-- ============================================================
-- 5. RENDEZ_VOUS
-- ============================================================
CREATE TABLE rendez_vous (
    id              INT         NOT NULL AUTO_INCREMENT,
    demande_id      INT         NOT NULL UNIQUE,
    date_heure      DATETIME    NOT NULL,
    duree_minutes   INT         NOT NULL DEFAULT 60,
    statut          ENUM(
                      'en_attente',
                      'confirme',
                      'annule',
                      'termine'
                    )           NOT NULL DEFAULT 'en_attente',
    lieu            VARCHAR(255) DEFAULT NULL,
    created_at      DATETIME    NOT NULL DEFAULT CURRENT_TIMESTAMP,

    PRIMARY KEY (id),
    FOREIGN KEY (demande_id) REFERENCES demandes(id) ON DELETE CASCADE
);

-- ============================================================
-- 6. DISPONIBILITES
-- ============================================================
CREATE TABLE disponibilites (
    id           INT        NOT NULL AUTO_INCREMENT,
    avocat_id    INT        NOT NULL,
    date         DATE       NOT NULL,
    heure_debut  TIME       NOT NULL,
    heure_fin    TIME       NOT NULL,
    est_libre    TINYINT(1) NOT NULL DEFAULT 1,

    PRIMARY KEY (id),
    FOREIGN KEY (avocat_id) REFERENCES avocats(id) ON DELETE CASCADE
);

-- ============================================================
-- 7. PORTFOLIOS
-- ============================================================
CREATE TABLE portfolios (
    id          INT          NOT NULL AUTO_INCREMENT,
    avocat_id   INT          NOT NULL,
    titre       VARCHAR(200) NOT NULL,
    description TEXT         NOT NULL,
    domaine     VARCHAR(100) DEFAULT NULL,
    date_ajout  DATE         NOT NULL DEFAULT (CURRENT_DATE),

    PRIMARY KEY (id),
    FOREIGN KEY (avocat_id) REFERENCES avocats(id) ON DELETE CASCADE
);

-- ============================================================
-- 8. NOTIFICATIONS
-- ============================================================
CREATE TABLE notifications (
    id                  INT         NOT NULL AUTO_INCREMENT,
    destinataire_id     INT         NOT NULL,
    role_destinataire   ENUM(
                          'client',
                          'avocat',
                          'administrateur'
                        )           NOT NULL,
    demande_id          INT         DEFAULT NULL,
    type                ENUM(
                          'nouvelle_demande',
                          'demande_acceptee',
                          'demande_refusee',
                          'rdv_confirme',
                          'rdv_annule',
                          'profil_verifie',
                          'message'
                        )           NOT NULL,
    message             TEXT        NOT NULL,
    est_lue             TINYINT(1)  NOT NULL DEFAULT 0,
    date_envoi          DATETIME    NOT NULL DEFAULT CURRENT_TIMESTAMP,

    PRIMARY KEY (id),
    FOREIGN KEY (demande_id) REFERENCES demandes(id) ON DELETE SET NULL
);
