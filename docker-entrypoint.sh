#!/bin/bash
set -e

# Optional: skip seeding if env var set
if [ "${SKIP_SEEDS}" != "1" ]; then
  echo "Checking DB for existing data..."
  # Use rails runner to check and run seeds only when Product count == 0
  bundle exec rails runner "puts 'Products count: ' + Product.count.to_s; if Product.count == 0; puts 'Seeding db...'; load Rails.root.join('db','seeds.rb'); else; puts 'Skipping seeds - products already exist'; end"
else
  echo "SKIP_SEEDS=1 set, skipping db:seed"
fi

# Exec the container's main process (what's passed as CMD in Dockerfile / docker-compose)
exec "$@"
