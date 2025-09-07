set -euo pipefail

# --- Config from assignment ---
PGHOST="127.0.0.1"
PGPORT="5432"
PGUSER="postgres"
PGDATABASE="postgres"
PGPASSWORD="postgres"
export PGPASSWORD

# CSVs must be in the same folder as this script
SUBMISSIONS_CSV="./submissions.csv"
COMMENTS_CSV="./comments.csv"
AUTHORS_CSV="./authors.csv"
SUBREDDITS_CSV="./subreddits.csv"

# Simple timer
ts() { date +%s; }
t0=$(ts)

echo "[1/6] Creating staging & final tables…"
psql -h "$PGHOST" -p "$PGPORT" -U "$PGUSER" -d "$PGDATABASE" -v ON_ERROR_STOP=1 -f 01_create_tables.sql

# Detect pg_bulkload
if command -v pg_bulkload >/dev/null 2>&1; then
  echo "[2/6] Using pg_bulkload for fast ingest into staging…"
  # Graders have pg_bulkload preinstalled; no install here.
  pg_bulkload bulkload_subreddits.ctl
  pg_bulkload bulkload_authors.ctl
  pg_bulkload bulkload_submissions.ctl
  pg_bulkload bulkload_comments.ctl
else
  echo "[2/6] pg_bulkload not found; falling back to psql \\copy (slower)…"
  psql -h "$PGHOST" -p "$PGPORT" -U "$PGUSER" -d "$PGDATABASE" -v ON_ERROR_STOP=1 <<SQL
\\copy staging_subreddits  from '${SUBREDDITS_CSV}'  with (format csv, header true, quote '"', escape '"')
\\copy staging_authors     from '${AUTHORS_CSV}'     with (format csv, header true, quote '"', escape '"')
\\copy staging_submissions from '${SUBMISSIONS_CSV}' with (format csv, header true, quote '"', escape '"')
\\copy staging_comments    from '${COMMENTS_CSV}'    with (format csv, header true, quote '"', escape '"')
SQL
fi

echo "[3/6] Transforming & inserting into final tables…"
psql -h "$PGHOST" -p "$PGPORT" -U "$PGUSER" -d "$PGDATABASE" -v ON_ERROR_STOP=1 -f 02_transform_insert.sql

echo "[4/6] Creating indexes…"
psql -h "$PGHOST" -p "$PGPORT" -U "$PGUSER" -d "$PGDATABASE" -v ON_ERROR_STOP=1 -f 03_indexes.sql

echo "[5/6] Creating constraints (PKs/FKs) after load…"
psql -h "$PGHOST" -p "$PGPORT" -U "$PGUSER" -d "$PGDATABASE" -v ON_ERROR_STOP=1 -f 04_constraints.sql

echo "[6/6] Analyze…"
psql -h "$PGHOST" -p "$PGPORT" -U "$PGUSER" -d "$PGDATABASE" -v ON_ERROR_STOP=1 -c "ANALYZE;"

t1=$(ts)
echo "Done in $((t1 - t0)) seconds."
