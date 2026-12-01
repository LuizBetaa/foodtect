#!/bin/bash
# Menjalankan server backend. Biarkan jendela Terminal ini terbuka selama demo.
cd "$(dirname "$0")"
source venv/bin/activate
python -m app.main
