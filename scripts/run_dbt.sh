#!/usr/bin/env bash

set -euo pipefail

if [ "$#" -ne 1 ]; then
  echo "Usage: $0 <dev|sit|uat|prod>"
  exit 1
fi

ENVIRONMENT="$1"

python -m pip install --upgrade pip
pip install dbt-core dbt-snowflake

export DBT_TARGET="${ENVIRONMENT}"
dbt deps --project-dir dbt --profiles-dir dbt
dbt build --project-dir dbt --profiles-dir dbt --target "${ENVIRONMENT}"
