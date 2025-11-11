# This file should ensure the existence of records required to run the application in every environment (production,
# development, test). The code here should be idempotent so that it can be executed at any point in every environment.
# The data can then be loaded with the bin/rails db:seed command (or created alongside the database with db:setup).
#
# Example:
#
#   ["Action", "Comedy", "Drama", "Horror"].each do |genre_name|
#     MovieGenre.find_or_create_by!(name: genre_name)
#   end

require "json"

path = Rails.root.join("db", "fruitList.json")
fruits = JSON.parse(File.read(path))

Fruit.delete_all

fruits.each do |f|
  Fruit.create!(
    name: f["name"],
    colors: f["colors"],
    in_season: f["in_season"]
  )
end