#!/bin/bash
# Sekali saja: membuat lingkungan Python dan memasang library backend.
cd "$(dirname "$0")"
python3 -m venv venv
source venv/bin/activate
python -m pip install --upgrade pip
pip install -r requirements.txt
echo ""
echo "Selesai. Taruh best_model.pt di folder models/, lalu jalankan: bash jalankan_server.sh"
