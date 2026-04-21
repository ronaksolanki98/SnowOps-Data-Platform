#!/usr/bin/env bash

set -euo pipefail

if [ "$#" -ne 1 ]; then
  echo "Usage: $0 <dev|sit|uat|prod>"
  exit 1
fi

ENVIRONMENT="$1"
CONFIG_FILE="config/schemachange-config.${ENVIRONMENT}.yml"

if [ ! -f "${CONFIG_FILE}" ]; then
  echo "Missing config file: ${CONFIG_FILE}"
  exit 1
fi

python -m pip install --upgrade pip
pip install schemachange snowflake-connector-python
schemachange deploy --config-folder config --config-file "schemachange-config.${ENVIRONMENT}.yml"
