#!/usr/bin/env bash
# exit on error
set -o errexit

bundle install
bundle exec rails assets:precompile
bundle exec rails assets:clean
bundle exec rails db:migrate

# Fix orphan attachments (DB records without S3 files)
bundle exec rails anime:fix_orphans
