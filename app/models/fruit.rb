class Fruit < ApplicationRecord
  # Scopes
  scope :by_color, ->(color) {
    return all if color.blank?

    where("? = ANY(colors)", color.downcase)
  }

  scope :by_in_season, ->(value) {
    return all if value.blank?

    bool = ActiveModel::Type::Boolean.new.cast(value)
    where(in_season: bool)
  }

  scope :by_name, ->(query) {
    return all if query.blank?

    where("LOWER(name) LIKE ?", "%#{query.downcase}%")
  }

  # Class Methods
  def self.filtered(params)
    by_color(params[:color])
      .by_in_season(params[:in_season])
      .by_name(params[:name])
      .order(:id)
  end

  # Instance Methods
  def as_api_json
    {
      name: name,
      colors: colors,
      in_season: in_season
    }
  end
end
