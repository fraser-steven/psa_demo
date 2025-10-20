class ComparisonsController < ApplicationController
    def new
      @players = Player.all
    end
  
    def create
      @players = Player.all
      @player1 = Player.find(params[:player1_id])
      @player2 = Player.find(params[:player2_id])
  
      prompt = <<~PROMPT
        Compare these two professional squash players and estimate a win probability for Player 1.
  
        Player 1: #{@player1.name}, ranking #{@player1.ranking}, from #{@player1.country}.
        Player 2: #{@player2.name}, ranking #{@player2.ranking}, from #{@player2.country}.
  
        Return a short paragraph of analysis, then on a new line write:
        "Confidence: XX%" where XX is a number 0–100 representing Player 1’s win chance.
      PROMPT
  
      client = OpenAI::Client.new(access_token: ENV["OPENAI_API_KEY"])
      response = client.chat(
        parameters: {
          model: "gpt-4o-mini",        # change model as needed
          messages: [{ role: "user", content: prompt }],
          temperature: 0.7
        }
      )
  
      raw = response.dig("choices", 0, "message", "content") || ""
      @analysis, confidence_line = raw.split(/Confidence:/i, 2)
      @confidence = confidence_line.to_s[/\d+/].to_i.clamp(0, 100)
  
      respond_to do |format|
        format.turbo_stream
        format.html { render :new }
      end
    rescue => e
      @analysis = "Sorry — an error occurred while calling the AI: #{e.message}"
      @confidence = 0
      respond_to do |format|
        format.turbo_stream
        format.html { render :new }
      end
    end
  end