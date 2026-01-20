"""
DAG Airflow - Modern Data Warehouse avec dbt
Pipeline automatisé : RAW → STAGING → MARTS
"""

from airflow import DAG
from airflow.operators.bash import BashOperator
from airflow.operators.python import PythonOperator
from datetime import datetime, timedelta
import logging

# Configuration par défaut
default_args = {
    'owner': 'data_engineer',
    'depends_on_past': False,
    'start_date': datetime(2024, 1, 1),
    'email_on_failure': False,
    'email_on_retry': False,
    'retries': 1,
    'retry_delay': timedelta(minutes=5),
}

# DAG
dag = DAG(
    'dbt_sales_dwh_pipeline',
    default_args=default_args,
    description='Pipeline dbt pour le Data Warehouse de ventes',
    schedule_interval='0 6 * * *',  # Tous les jours à 6h du matin
    catchup=False,
    tags=['dbt', 'data-warehouse', 'sales'],
)

# Task 1: dbt deps (installer les packages)
dbt_deps = BashOperator(
    task_id='dbt_deps',
    bash_command='cd /opt/airflow/dbt/sales_dwh && dbt deps',
    dag=dag,
)

# Task 2: dbt run staging (Bronze → Silver)
dbt_run_staging = BashOperator(
    task_id='dbt_run_staging',
    bash_command='cd /opt/airflow/dbt/sales_dwh && dbt run --select staging',
    dag=dag,
)

# Task 3: dbt test staging (validation Silver)
dbt_test_staging = BashOperator(
    task_id='dbt_test_staging',
    bash_command='cd /opt/airflow/dbt/sales_dwh && dbt test --select staging',
    dag=dag,
)

# Task 4: dbt run marts (Silver → Gold)
dbt_run_marts = BashOperator(
    task_id='dbt_run_marts',
    bash_command='cd /opt/airflow/dbt/sales_dwh && dbt run --select marts',
    dag=dag,
)

# Task 5: dbt test marts (validation Gold)
dbt_test_marts = BashOperator(
    task_id='dbt_test_marts',
    bash_command='cd /opt/airflow/dbt/sales_dwh && dbt test --select marts',
    dag=dag,
)

# Task 6: dbt docs generate
dbt_docs_generate = BashOperator(
    task_id='dbt_docs_generate',
    bash_command='cd /opt/airflow/dbt/sales_dwh && dbt docs generate',
    dag=dag,
)

# Task 7: Notification de succès
def log_success(**context):
    logging.info("✅ Pipeline dbt terminé avec succès !")
    logging.info(f"Execution date: {context['execution_date']}")
    logging.info(f"Total sales processed from fact_sales")

success_notification = PythonOperator(
    task_id='success_notification',
    python_callable=log_success,
    dag=dag,
)

# Définir les dépendances (ordre d'exécution)
dbt_deps >> dbt_run_staging >> dbt_test_staging >> dbt_run_marts >> dbt_test_marts >> dbt_docs_generate >> success_notification
