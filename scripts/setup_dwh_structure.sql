-- ============================================
-- Setup Data Warehouse Structure
-- Database unique avec schémas séparés
-- ============================================

-- Se connecter à dwh_analytics
\c dwh_analytics

-- Créer les schémas
CREATE SCHEMA IF NOT EXISTS raw;
CREATE SCHEMA IF NOT EXISTS staging;
CREATE SCHEMA IF NOT EXISTS marts;

-- Supprimer les anciennes tables si elles existent
DROP TABLE IF EXISTS raw.raw_orders CASCADE;
DROP TABLE IF EXISTS raw.raw_customers CASCADE;
DROP TABLE IF EXISTS raw.raw_products CASCADE;
DROP TABLE IF EXISTS raw.raw_stores CASCADE;

-- Créer les tables RAW dans le schéma raw
CREATE TABLE raw.raw_customers (
    customer_id INTEGER PRIMARY KEY,
    first_name VARCHAR(100),
    last_name VARCHAR(100),
    email VARCHAR(200),
    phone VARCHAR(50),
    address VARCHAR(500),
    city VARCHAR(100),
    country VARCHAR(100),
    postal_code VARCHAR(20),
    registration_date DATE,
    customer_segment VARCHAR(50)
);

CREATE TABLE raw.raw_products (
    product_id INTEGER PRIMARY KEY,
    product_name VARCHAR(200),
    category VARCHAR(100),
    subcategory VARCHAR(100),
    brand VARCHAR(100),
    unit_price DECIMAL(10,2),
    cost_price DECIMAL(10,2),
    weight_kg DECIMAL(10,2),
    is_active BOOLEAN
);

CREATE TABLE raw.raw_stores (
    store_id INTEGER PRIMARY KEY,
    store_name VARCHAR(200),
    store_type VARCHAR(50),
    city VARCHAR(100),
    country VARCHAR(100),
    opening_date DATE,
    surface_m2 INTEGER
);

CREATE TABLE raw.raw_orders (
    order_id INTEGER PRIMARY KEY,
    customer_id INTEGER,
    product_id INTEGER,
    store_id INTEGER,
    order_date TIMESTAMP,
    quantity INTEGER,
    unit_price DECIMAL(10,2),
    discount_percent DECIMAL(5,2),
    shipping_cost DECIMAL(10,2),
    payment_method VARCHAR(50),
    order_status VARCHAR(50)
);

-- Afficher les schémas et tables
\dn
\dt raw.*
