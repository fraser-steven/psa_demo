class PlayersController < ApplicationController
  def index
    query = params[:query]
    gender = params[:gender] || "mens"
    
    if query.present?
      if gender == "womens"
        @womens_players = Player.where(gender: "female").where("name ILIKE ? OR country ILIKE ?", "%#{query}%", "%#{query}%").order(:ranking)
        @mens_players = Player.where(gender: "male").order(:ranking)
      else
        @mens_players = Player.where(gender: "male").where("name ILIKE ? OR country ILIKE ?", "%#{query}%", "%#{query}%").order(:ranking)
        @womens_players = Player.where(gender: "female").order(:ranking)
      end
    else
      @mens_players = Player.where(gender: "male").order(:ranking)
      @womens_players = Player.where(gender: "female").order(:ranking)
    end
  end
  
  def show
    @player = Player.find(params[:id])
  end
end