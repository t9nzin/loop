# This file is auto-generated from the current state of the database. Instead
# of editing this file, please use the migrations feature of Active Record to
# incrementally modify your database, and then regenerate this schema definition.
#
# This file is the source Rails uses to define your schema when running `bin/rails
# db:schema:load`. When creating a new database, `bin/rails db:schema:load` tends to
# be faster and is potentially less error prone than running all of your
# migrations from scratch. Old migrations may fail to apply correctly if those
# migrations use external dependencies or application code.
#
# It's strongly recommended that you check this file into your version control system.

ActiveRecord::Schema[8.1].define(version: 2025_12_08_220848) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "active_storage_attachments", force: :cascade do |t|
    t.bigint "blob_id", null: false
    t.datetime "created_at", null: false
    t.string "name", null: false
    t.bigint "record_id", null: false
    t.string "record_type", null: false
    t.index ["blob_id"], name: "index_active_storage_attachments_on_blob_id"
    t.index ["record_type", "record_id", "name", "blob_id"], name: "index_active_storage_attachments_uniqueness", unique: true
  end

  create_table "active_storage_blobs", force: :cascade do |t|
    t.bigint "byte_size", null: false
    t.string "checksum"
    t.string "content_type"
    t.datetime "created_at", null: false
    t.string "filename", null: false
    t.string "key", null: false
    t.text "metadata"
    t.string "service_name", null: false
    t.index ["key"], name: "index_active_storage_blobs_on_key", unique: true
  end

  create_table "active_storage_variant_records", force: :cascade do |t|
    t.bigint "blob_id", null: false
    t.string "variation_digest", null: false
    t.index ["blob_id", "variation_digest"], name: "index_active_storage_variant_records_uniqueness", unique: true
  end

  create_table "animes", force: :cascade do |t|
    t.date "aired_from"
    t.string "cover_url"
    t.datetime "created_at", null: false
    t.integer "episodes"
    t.string "genre"
    t.text "genres"
    t.integer "mal_id"
    t.decimal "score"
    t.string "status"
    t.text "synopsis"
    t.string "title"
    t.datetime "updated_at", null: false
    t.index ["genre"], name: "index_animes_on_genre"
    t.index ["mal_id"], name: "index_animes_on_mal_id", unique: true
    t.index ["score"], name: "index_animes_on_score"
  end

  create_table "favorites", force: :cascade do |t|
    t.bigint "anime_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.bigint "user_id", null: false
    t.index ["anime_id"], name: "index_favorites_on_anime_id"
    t.index ["created_at"], name: "index_favorites_on_created_at"
    t.index ["user_id", "anime_id"], name: "index_favorites_on_user_id_and_anime_id", unique: true
    t.index ["user_id"], name: "index_favorites_on_user_id"
  end

  create_table "recommendations", force: :cascade do |t|
    t.bigint "anime_id", null: false
    t.datetime "computed_at", null: false
    t.datetime "created_at", null: false
    t.integer "rank", null: false
    t.decimal "score", precision: 10, scale: 6, null: false
    t.jsonb "score_breakdown", default: {}
    t.datetime "updated_at", null: false
    t.bigint "user_id", null: false
    t.index ["anime_id"], name: "index_recommendations_on_anime_id"
    t.index ["computed_at"], name: "index_recommendations_on_computed_at"
    t.index ["user_id", "anime_id"], name: "index_recommendations_on_user_id_and_anime_id", unique: true
    t.index ["user_id", "rank"], name: "index_recommendations_on_user_id_and_rank", unique: true
    t.index ["user_id", "score"], name: "index_recommendations_on_user_id_and_score", order: { score: :desc }
    t.index ["user_id"], name: "index_recommendations_on_user_id"
  end

  create_table "reviews", force: :cascade do |t|
    t.integer "anime_id", null: false
    t.text "comment"
    t.datetime "created_at", null: false
    t.float "rating"
    t.datetime "updated_at", null: false
    t.integer "user_id", null: false
    t.index ["anime_id"], name: "index_reviews_on_anime_id"
    t.index ["created_at"], name: "index_reviews_on_created_at"
    t.index ["user_id", "rating"], name: "index_reviews_on_user_id_and_rating"
    t.index ["user_id"], name: "index_reviews_on_user_id"
  end

  create_table "users", force: :cascade do |t|
    t.datetime "confirmation_sent_at"
    t.string "confirmation_token"
    t.datetime "confirmed_at"
    t.datetime "created_at", null: false
    t.string "email", default: "", null: false
    t.string "encrypted_password", default: "", null: false
    t.datetime "remember_created_at"
    t.datetime "reset_password_sent_at"
    t.string "reset_password_token"
    t.string "unconfirmed_email"
    t.datetime "updated_at", null: false
    t.index ["confirmation_token"], name: "index_users_on_confirmation_token", unique: true
    t.index ["email"], name: "index_users_on_email", unique: true
    t.index ["reset_password_token"], name: "index_users_on_reset_password_token", unique: true
  end

  create_table "watchlists", force: :cascade do |t|
    t.bigint "anime_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.bigint "user_id", null: false
    t.index ["anime_id"], name: "index_watchlists_on_anime_id"
    t.index ["created_at"], name: "index_watchlists_on_created_at"
    t.index ["user_id", "anime_id"], name: "index_watchlists_on_user_id_and_anime_id", unique: true
    t.index ["user_id"], name: "index_watchlists_on_user_id"
  end

  add_foreign_key "active_storage_attachments", "active_storage_blobs", column: "blob_id"
  add_foreign_key "active_storage_variant_records", "active_storage_blobs", column: "blob_id"
  add_foreign_key "favorites", "animes"
  add_foreign_key "favorites", "users"
  add_foreign_key "recommendations", "animes"
  add_foreign_key "recommendations", "users"
  add_foreign_key "reviews", "animes"
  add_foreign_key "reviews", "users"
  add_foreign_key "watchlists", "animes"
  add_foreign_key "watchlists", "users"
end
