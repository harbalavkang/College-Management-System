#!/usr/bin/env bash
set -e
cd "$(dirname "$0")/.."
python3 -m venv .venv
source .venv/bin/activate
pip install -r backend/requirements.txt
[ -f .env ] || cp .env.example .env
python scripts/create_admin.py
python backend/app.py
