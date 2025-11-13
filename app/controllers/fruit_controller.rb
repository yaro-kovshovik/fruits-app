# app/controllers/fruit_controller.rb
class FruitController < ApplicationController
  def index
    @colors = Fruit.pluck(:colors).flatten.uniq.sort
    @fruits = Fruit.filtered(params)

    respond_to do |format|
      format.html
      format.json do
        render json: {
          value: (@fruits.presence&.map(&:as_api_json))
        }
      end
    end
  end
end
