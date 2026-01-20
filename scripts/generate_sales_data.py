"""
Script de génération de données de ventes e-commerce
Génère des données réalistes pour le Data Warehouse
"""

import pandas as pd
from faker import Faker
import random
from datetime import datetime, timedelta
import psycopg2
from psycopg2.extras import execute_values
import os
from dotenv import load_dotenv

# Charger les variables d'environnement
load_dotenv()

# Configuration
fake = Faker(['fr_FR', 'en_US', 'de_DE', 'es_ES', 'it_IT'])
random.seed(42)

# Paramètres
NUM_CUSTOMERS = 500
NUM_PRODUCTS = 100
NUM_STORES = 10
NUM_ORDERS = 5000
START_DATE = datetime(2023, 1, 1)
END_DATE = datetime(2024, 12, 31)

# Connexion PostgreSQL
DB_CONFIG = {
    'host': os.getenv('POSTGRES_HOST', 'localhost'),
    'port': int(os.getenv('POSTGRES_PORT', 5432)),
    'user': os.getenv('POSTGRES_USER', 'airflow'),
    'password': os.getenv('POSTGRES_PASSWORD', 'airflow'),
    'database': 'dwh_analytics'  # ← CHANGÉ ICI
}

def get_connection():
    """Créer une connexion PostgreSQL"""
    return psycopg2.connect(**DB_CONFIG)

def create_tables():
    """Créer les tables dans dwh_analytics.raw"""
    conn = get_connection()
    cur = conn.cursor()
    
    # Créer le schéma raw s'il n'existe pas
    cur.execute("CREATE SCHEMA IF NOT EXISTS raw;")
    
    # Table customers
    cur.execute("""
        DROP TABLE IF EXISTS raw.raw_orders CASCADE;
        DROP TABLE IF EXISTS raw.raw_customers CASCADE;
        DROP TABLE IF EXISTS raw.raw_products CASCADE;
        DROP TABLE IF EXISTS raw.raw_stores CASCADE;
        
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
    """)
    
    conn.commit()
    cur.close()
    conn.close()
    print("✅ Tables créées dans dwh_analytics.raw")


def generate_customers():
    """Générer des clients"""
    customers = []
    segments = ['Premium', 'Standard', 'Budget']
    
    for i in range(1, NUM_CUSTOMERS + 1):
        customers.append({
            'customer_id': i,
            'first_name': fake.first_name(),
            'last_name': fake.last_name(),
            'email': fake.email(),
            'phone': fake.phone_number(),
            'address': fake.street_address(),
            'city': fake.city(),
            'country': random.choice(['France', 'Germany', 'Spain', 'Italy', 'UK']),
            'postal_code': fake.postcode(),
            'registration_date': fake.date_between(start_date='-3y', end_date='today'),
            'customer_segment': random.choice(segments)
        })
    
    return pd.DataFrame(customers)

def generate_products():
    """Générer des produits"""
    categories = {
        'Electronics': ['Smartphones', 'Laptops', 'Tablets', 'Accessories'],
        'Clothing': ['Men', 'Women', 'Kids', 'Shoes'],
        'Home': ['Furniture', 'Decoration', 'Kitchen', 'Bedding'],
        'Sports': ['Fitness', 'Outdoor', 'Team Sports', 'Water Sports']
    }
    
    brands = ['BrandA', 'BrandB', 'BrandC', 'BrandD', 'BrandE']
    
    products = []
    for i in range(1, NUM_PRODUCTS + 1):
        category = random.choice(list(categories.keys()))
        subcategory = random.choice(categories[category])
        unit_price = round(random.uniform(10, 1000), 2)
        cost_price = round(unit_price * random.uniform(0.4, 0.7), 2)
        
        products.append({
            'product_id': i,
            'product_name': f'{subcategory} Product {i}',
            'category': category,
            'subcategory': subcategory,
            'brand': random.choice(brands),
            'unit_price': unit_price,
            'cost_price': cost_price,
            'weight_kg': round(random.uniform(0.1, 10), 2),
            'is_active': random.choice([True, True, True, False])  # 75% actifs
        })
    
    return pd.DataFrame(products)

def generate_stores():
    """Générer des magasins"""
    stores = []
    store_types = ['Flagship', 'Standard', 'Outlet']
    cities = ['Paris', 'Berlin', 'Madrid', 'Rome', 'London', 'Lyon', 'Munich', 'Barcelona']
    
    for i in range(1, NUM_STORES + 1):
        city = random.choice(cities)
        stores.append({
            'store_id': i,
            'store_name': f'{city} Store {i}',
            'store_type': random.choice(store_types),
            'city': city,
            'country': 'France' if city in ['Paris', 'Lyon'] else 'Germany' if city in ['Berlin', 'Munich'] else 'Spain' if city == 'Barcelona' else 'Italy' if city == 'Rome' else 'UK',
            'opening_date': fake.date_between(start_date='-5y', end_date='-1y'),
            'surface_m2': random.randint(200, 2000)
        })
    
    return pd.DataFrame(stores)

def generate_orders(customers_df, products_df, stores_df):
    """Générer des commandes"""
    orders = []
    payment_methods = ['Credit Card', 'Debit Card', 'PayPal', 'Cash', 'Bank Transfer']
    statuses = ['Completed', 'Completed', 'Completed', 'Completed', 'Cancelled', 'Returned']
    
    for i in range(1, NUM_ORDERS + 1):
        customer_id = random.choice(customers_df['customer_id'].tolist())
        product_id = random.choice(products_df['product_id'].tolist())
        store_id = random.choice(stores_df['store_id'].tolist())
        
        product = products_df[products_df['product_id'] == product_id].iloc[0]
        unit_price = product['unit_price']
        
        quantity = random.randint(1, 5)
        discount = random.choice([0, 0, 0, 5, 10, 15, 20])
        
        orders.append({
            'order_id': i,
            'customer_id': customer_id,
            'product_id': product_id,
            'store_id': store_id,
            'order_date': fake.date_time_between(start_date=START_DATE, end_date=END_DATE),
            'quantity': quantity,
            'unit_price': unit_price,
            'discount_percent': discount,
            'shipping_cost': round(random.uniform(0, 20), 2),
            'payment_method': random.choice(payment_methods),
            'order_status': random.choice(statuses)
        })
    
    return pd.DataFrame(orders)

def insert_data(table_name, df):
    """Insérer les données dans PostgreSQL"""
    conn = get_connection()
    cur = conn.cursor()
    
    columns = df.columns.tolist()
    values = [tuple(row) for row in df.values]
    
    # Utiliser le schéma raw
    query = f"""
        INSERT INTO raw.{table_name} ({', '.join(columns)})
        VALUES %s
    """
    
    execute_values(cur, query, values)
    conn.commit()
    cur.close()
    conn.close()
    
    print(f"✅ {len(df)} lignes insérées dans raw.{table_name}")


def main():
    print("🚀 Génération des données de ventes...")
    
    # Créer les tables
    create_tables()
    
    # Générer les données
    print("\n📊 Génération des customers...")
    customers_df = generate_customers()
    
    print("📦 Génération des products...")
    products_df = generate_products()
    
    print("🏪 Génération des stores...")
    stores_df = generate_stores()
    
    print("🛒 Génération des orders...")
    orders_df = generate_orders(customers_df, products_df, stores_df)
    
    # Insérer les données
    print("\n💾 Insertion des données dans PostgreSQL...")
    insert_data('raw_customers', customers_df)
    insert_data('raw_products', products_df)
    insert_data('raw_stores', stores_df)
    insert_data('raw_orders', orders_df)
    
    # Statistiques
    print("\n📈 STATISTIQUES :")
    print(f"   Customers : {len(customers_df)}")
    print(f"   Products  : {len(products_df)}")
    print(f"   Stores    : {len(stores_df)}")
    print(f"   Orders    : {len(orders_df)}")
    print(f"   Revenue   : ${orders_df['unit_price'].sum() * orders_df['quantity'].sum():,.2f}")
    
    print("\n✅ Données générées avec succès dans dwh_raw !")

if __name__ == "__main__":
    main()
