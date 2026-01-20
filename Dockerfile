FROM apache/airflow:2.8.1-python3.11

# Passer en root pour installer les dépendances
USER root

# Installer les dépendances système si nécessaire
RUN apt-get update && \
    apt-get install -y --no-install-recommends \
    git \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/*

# Repasser en utilisateur airflow
USER airflow

# Copier le fichier requirements
COPY requirements-docker.txt /requirements-docker.txt

# Installer les dépendances Python
RUN pip install --no-cache-dir --user -r /requirements-docker.txt
