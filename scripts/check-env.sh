#!/bin/bash
set -e

ENV_FILE="${1:-.env}"
EXAMPLE_FILE="${2:-.env.example}"

if [ ! -f "$ENV_FILE" ]; then
  echo "ERROR: $ENV_FILE not found"
  echo "Run: cp .env.example .env"
  exit 1
fi

MISSING=0
while IFS= read -r line; do
  # Skip comments and empty lines
  [[ "$line" =~ ^#.*$ || -z "$line" ]] && continue

  # Extract variable name
  VAR_NAME=$(echo "$line" | cut -d'=' -f1)

  # Check if variable exists in .env
  if ! grep -q "^${VAR_NAME}=" "$ENV_FILE" 2>/dev/null; then
    echo "MISSING: $VAR_NAME"
    MISSING=$((MISSING + 1))
  fi

  # Check for placeholder values
  VALUE=$(grep "^${VAR_NAME}=" "$ENV_FILE" 2>/dev/null | cut -d'=' -f2-)
  if [[ "$VALUE" == *"CHANGE_ME"* ]]; then
    echo "PLACEHOLDER: $VAR_NAME still has default value"
    MISSING=$((MISSING + 1))
  fi
done < "$EXAMPLE_FILE"

if [ $MISSING -gt 0 ]; then
  echo ""
  echo "Found $MISSING issue(s). Fix .env before deploying."
  exit 1
fi

echo "All environment variables are set."
