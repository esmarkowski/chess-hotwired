# This file should ensure the existence of records required to run the application in every environment (production,
# development, test). The code here should be idempotent so that it can be executed at any point in every environment.
# The data can then be loaded with the bin/rails db:seed command (or created alongside the database with db:setup).
#
# Example:
#
#   ["Action", "Comedy", "Drama", "Horror"].each do |genre_name|
#     MovieGenre.find_or_create_by!(name: genre_name)
#   end

# Seed a test user in non-production environments
seed_email = "spencer.markowski@gmail.com"
seed_password = "test1234!"

user = User.find_or_initialize_by(email: seed_email)
user.password = seed_password
user.password_confirmation = seed_password
user.save!

Rails.logger.info("Seeded user: #{seed_email}")

# Seed sound events
SoundEvent.seed_defaults!
Rails.logger.info("Seeded #{SoundEvent.count} sound events")
