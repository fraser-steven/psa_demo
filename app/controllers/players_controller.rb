class PlayersController < ApplicationController
    def index
      if params[:query].present?
        @players = Player.search(params[:query]).order(:ranking)
      else
        @players = Player.all.order(:ranking)
      end
    end
  
    def show
      @player = Player.find(params[:id])
    end
  end