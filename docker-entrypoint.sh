#!/bin/bash
set -e

echo "Waiting for database..."
until bundle exec rails runner "ActiveRecord::Base.connection.execute('SELECT 1')" 2>/dev/null; do
  echo "Database not ready, retrying..."
  sleep 2
done

if [ "${SKIP_DB_SETUP}" != "true" ]; then
  echo "Preparing database..."
  bundle exec rails db:prepare
  bundle exec rails db:seed
fi

echo "Starting: $@"
exec "$@"
