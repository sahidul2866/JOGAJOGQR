#!/usr/bin/env bash
set -euo pipefail

DB_NAME="${POSTGRES_DB:-jogajog}"
DB_USER="${POSTGRES_USER:-jogajog}"
DB_PASSWORD="${POSTGRES_PASSWORD:-jogajog}"

if ! command -v psql >/dev/null 2>&1; then
  echo "psql not found. Install PostgreSQL locally or update backend/.env DATABASE_URL."
  exit 1
fi

if ! psql -d postgres -tAc "SELECT 1 FROM pg_roles WHERE rolname='${DB_USER}'" | grep -q 1; then
  echo "Creating PostgreSQL role: ${DB_USER}"
  psql -d postgres -c "CREATE ROLE ${DB_USER} WITH LOGIN PASSWORD '${DB_PASSWORD}';"
fi

if ! psql -d postgres -tAc "SELECT 1 FROM pg_database WHERE datname='${DB_NAME}'" | grep -q 1; then
  echo "Creating PostgreSQL database: ${DB_NAME}"
  psql -d postgres -c "CREATE DATABASE ${DB_NAME} OWNER ${DB_USER};"
fi
