#!/bin/sh
# One-shot job: creates/updates the application runtime user (backend-user) and
# the pgAdmin user (pgadmin-user), and keeps their table privileges in sync.
#
# Idempotent: safe to run on every `docker compose up`, both on a fresh volume
# and on an existing database. Passwords are read from the environment and are
# reset to the current env values on each run.
#
# Expected environment:
#   PGHOST, PGPORT, PGUSER (owner), PGPASSWORD, PGDATABASE
#   BACKEND_USER_PASSWORD, PGADMIN_USER_PASSWORD
#
# The owner role (PGUSER) must be the role that runs Prisma migrations, because
# default privileges are attached to that role.
set -eu

: "${PGHOST:=postgres}"
: "${PGPORT:=5432}"
: "${PGUSER:?PGUSER must be set}"
: "${PGPASSWORD:?PGPASSWORD must be set}"
: "${PGDATABASE:?PGDATABASE must be set}"
: "${BACKEND_USER_PASSWORD:?BACKEND_USER_PASSWORD must be set}"
: "${PGADMIN_USER_PASSWORD:?PGADMIN_USER_PASSWORD must be set}"

export PGHOST PGPORT PGUSER PGPASSWORD PGDATABASE

psql --no-psqlrc --set=ON_ERROR_STOP=1 \
  --set=owner_role="$PGUSER" \
  --set=backend_password="$BACKEND_USER_PASSWORD" \
  --set=pgadmin_password="$PGADMIN_USER_PASSWORD" <<'SQL'
-- Create the login roles if they do not exist, then sync their passwords.
SELECT format('CREATE ROLE %I LOGIN', 'backend-user')
WHERE NOT EXISTS (SELECT FROM pg_roles WHERE rolname = 'backend-user')\gexec
ALTER ROLE "backend-user" WITH LOGIN PASSWORD :'backend_password';

SELECT format('CREATE ROLE %I LOGIN', 'pgadmin-user')
WHERE NOT EXISTS (SELECT FROM pg_roles WHERE rolname = 'pgadmin-user')\gexec
ALTER ROLE "pgadmin-user" WITH LOGIN PASSWORD :'pgadmin_password';

-- Database and schema access.
SELECT format(
  'GRANT CONNECT ON DATABASE %I TO %I, %I',
  current_database(), 'backend-user', 'pgadmin-user'
)\gexec
GRANT USAGE ON SCHEMA public TO "backend-user", "pgadmin-user";

-- Existing objects: table data only (no DDL), plus sequence usage for inserts.
GRANT SELECT, INSERT, UPDATE, DELETE
  ON ALL TABLES IN SCHEMA public
  TO "backend-user", "pgadmin-user";
GRANT USAGE, SELECT
  ON ALL SEQUENCES IN SCHEMA public
  TO "backend-user", "pgadmin-user";

-- Future objects created by migrations (run as the owner role).
ALTER DEFAULT PRIVILEGES FOR ROLE :"owner_role" IN SCHEMA public
  GRANT SELECT, INSERT, UPDATE, DELETE ON TABLES
  TO "backend-user", "pgadmin-user";
ALTER DEFAULT PRIVILEGES FOR ROLE :"owner_role" IN SCHEMA public
  GRANT USAGE, SELECT ON SEQUENCES
  TO "backend-user", "pgadmin-user";
SQL
