#!/usr/bin/env bash
# exit on error
set -o errexit

bundle install
bundle exec rails assets:precompile
bundle exec rails assets:clean
bundle exec rails db:migrate

# One-time migration: Migrate anime images to Active Storage/S3
# TODO: Remove this line after first successful deploy
bundle exec rails "anime:migrate_to_active_storage[100]"
