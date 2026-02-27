#!/bin/bash
# Create Cloud Storage Buckets for ETL Pipeline
# Reads bucket names and region from .env in the project root
#
# Usage: ./scripts/create_buckets.sh

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"

# Load .env
if [ -f "$PROJECT_ROOT/.env" ]; then
    TMP_ENV=$(mktemp)
    grep -v '^[[:space:]]*#' "$PROJECT_ROOT/.env" | grep -v '^[[:space:]]*$' | tr -d '\r' > "$TMP_ENV"
    set -o allexport
    source "$TMP_ENV"
    set +o allexport
    rm -f "$TMP_ENV"
else
    echo "ERROR: .env file not found at $PROJECT_ROOT/.env"
    exit 1
fi

# Validate required variables
for var in GCP_PROJECT_ID GCS_REGION GCS_RAW_BUCKET GCS_STAGING_BUCKET GCS_PROCESSED_BUCKET; do
    if [ -z "${!var}" ]; then
        echo "ERROR: $var is not set in .env"
        exit 1
    fi
done

echo "=========================================="
echo "  Creating Cloud Storage Buckets"
echo "=========================================="
echo "  Project : $GCP_PROJECT_ID"
echo "  Region  : $GCS_REGION"
echo ""

create_bucket() {
    local name="$1"
    if gsutil ls -b "gs://${name}" &>/dev/null; then
        echo "  ⚠️  Already exists: gs://${name}"
    else
        gsutil mb -p "$GCP_PROJECT_ID" -l "$GCS_REGION" "gs://${name}"
        echo "  ✅ Created: gs://${name}"
    fi
}

create_bucket "$GCS_RAW_BUCKET"
create_bucket "$GCS_STAGING_BUCKET"
create_bucket "$GCS_PROCESSED_BUCKET"

echo ""
echo "=========================================="
echo "  Done!"
echo "=========================================="
echo "  gs://$GCS_RAW_BUCKET"
echo "  gs://$GCS_STAGING_BUCKET"
echo "  gs://$GCS_PROCESSED_BUCKET"
echo ""
echo "Verify with: gsutil ls"
