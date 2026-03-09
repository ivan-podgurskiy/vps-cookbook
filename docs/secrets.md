# Secrets Management

## Approach

Secrets are stored in a `.env` file on the server. This file is never committed to git.

## Setup

```bash
cp .env.example .env
chmod 600 .env
nano .env  # fill in real values
```

## Validation

```bash
bash scripts/check-env.sh
```

This script checks:
- All variables from `.env.example` exist in `.env`
- No placeholder values (`CHANGE_ME`) remain

## Security Rules

1. `.env` is in `.gitignore` — never commit it
2. Set permissions: `chmod 600 .env`
3. Only the deploy user should have read access
4. Rotate secrets periodically
5. Use strong, unique passwords (generate with `openssl rand -base64 32`)

## Generating Secrets

```bash
# Generate a random password
openssl rand -base64 32

# Generate API secret key
openssl rand -hex 32
```
