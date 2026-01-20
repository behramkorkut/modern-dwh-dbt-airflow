

-- ============================================
-- Script d'initialisation PostgreSQL
-- Création des bases de données DWH
-- ============================================

-- Base Airflow (déjà créée par défaut)
-- Rien à faire ici

-- Base RAW (Bronze Layer)
CREATE DATABASE dwh_raw;
COMMENT ON DATABASE dwh_raw IS 'Data Warehouse - Raw/Bronze Layer';

-- Base ANALYTICS (Gold Layer)
CREATE DATABASE dwh_analytics;
COMMENT ON DATABASE dwh_analytics IS 'Data Warehouse - Analytics/Gold Layer';

-- Afficher les bases créées
\l
