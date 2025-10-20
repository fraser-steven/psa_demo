class ComparisonsController < ApplicationController
  def new
    @players = Player.all
  end

  def create
    @players = Player.all
    @player1 = Player.find(params[:player1_id])
    @player2 = Player.find(params[:player2_id])
  
    Rails.logger.info "Player 1: #{@player1.inspect}"
    Rails.logger.info "Player 2: #{@player2.inspect}"
    
    # Get recent match results for both players (mock data for demonstration)
    player1_matches = get_recent_matches(@player1)
    player2_matches = get_recent_matches(@player2)
  
    prompt = <<~PROMPT
      You are a squash analytics expert. Compare these two professional squash players and estimate a win probability for Player 1.
      
      Player 1: #{@player1.name}, ranking #{@player1.ranking}, from #{@player1.country}.
      Recent results for #{@player1.name}:
      #{player1_matches.map { |m| "- #{m[:result]} against #{m[:opponent]} (#{m[:score]})" }.join("\n")}
      
      Player 2: #{@player2.name}, ranking #{@player2.ranking}, from #{@player2.country}.
      Recent results for #{@player2.name}:
      #{player2_matches.map { |m| "- #{m[:result]} against #{m[:opponent]} (#{m[:score]})" }.join("\n")}
      
      Provide an in-depth analysis (approximately 150 words) of how these players match up against each other.
      Consider playing style, recent form, head-to-head history, and court preferences.
      
      End your analysis with:
      "Confidence: XX%" where XX is a number 0–100 representing Player 1's win chance.
    PROMPT
  
    Rails.logger.info "API Key present? #{ENV["OPENAI_API_KEY"].present? ? 'Yes' : 'No'}"
    Rails.logger.info "Prompt: #{prompt}"
  
    # Use mock data while API quota is exceeded
    if Rails.env.development? && ENV['USE_MOCK_DATA'] == 'true'
      Rails.logger.info "Using mock data for development"
      @analysis, @confidence = generate_mock_analysis(@player1, @player2, player1_matches, player2_matches)
    else
      # Make the real API call
      client = OpenAI::Client.new(access_token: ENV["OPENAI_API_KEY"])
      response = client.chat(
        parameters: {
          model: "gpt-4o-mini",        # change model as needed
          messages: [{ role: "user", content: prompt }],
          temperature: 0.7,
          max_tokens: 500
        }
      )
    
      Rails.logger.info "OpenAI API Response: #{response.inspect}"
    
      raw = response.dig("choices", 0, "message", "content") || ""
      Rails.logger.info "Raw response content: #{raw}"
    
      @analysis, confidence_line = raw.split(/Confidence:/i, 2)
      @confidence = confidence_line.to_s[/\d+/].to_i.clamp(0, 100)
    end
    
    Rails.logger.info "Analysis: #{@analysis}"
    Rails.logger.info "Confidence: #{@confidence}"
    
    respond_to do |format|
      format.turbo_stream
      format.html { render :new }
    end
  rescue => e
    Rails.logger.error "ERROR: #{e.class}: #{e.message}"
    Rails.logger.error e.backtrace.join("\n")
    
    @analysis = "Sorry — an error occurred while calling the AI: #{e.message}"
    @confidence = 0
    respond_to do |format|
      format.turbo_stream
      format.html { render :new }
    end
  end
  
  private
  
  def get_recent_matches(player)
    # Mock data - in a real app, you would fetch this from your database
    case player.name
    when "Mostafa Asal"
      [
        {result: "Win", opponent: "Paul Coll", score: "11-7, 11-9, 11-8"},
        {result: "Win", opponent: "Ali Farag", score: "11-9, 9-11, 11-7, 11-6"},
        {result: "Loss", opponent: "Diego Elias", score: "8-11, 7-11, 11-9, 9-11"}
      ]
    when "Diego Elias"
      [
        {result: "Win", opponent: "Mostafa Asal", score: "11-8, 11-7, 9-11, 11-9"},
        {result: "Win", opponent: "Mohamed ElShorbagy", score: "11-6, 11-9, 11-7"},
        {result: "Loss", opponent: "Ali Farag", score: "9-11, 11-8, 5-11, 8-11"}
      ]
    when "Ali Farag"
      [
        {result: "Win", opponent: "Diego Elias", score: "11-9, 8-11, 11-5, 11-8"},
        {result: "Loss", opponent: "Mostafa Asal", score: "9-11, 11-9, 7-11, 6-11"},
        {result: "Win", opponent: "Paul Coll", score: "11-7, 11-9, 9-11, 11-8"}
      ]
    when "Paul Coll"
      [
        {result: "Loss", opponent: "Mostafa Asal", score: "7-11, 9-11, 8-11"},
        {result: "Loss", opponent: "Ali Farag", score: "7-11, 9-11, 11-9, 8-11"},
        {result: "Win", opponent: "Mohamed ElShorbagy", score: "11-9, 8-11, 11-7, 11-8"}
      ]
    when "Mohamed ElShorbagy"
      [
        {result: "Loss", opponent: "Diego Elias", score: "6-11, 9-11, 7-11"},
        {result: "Loss", opponent: "Paul Coll", score: "9-11, 11-8, 7-11, 8-11"},
        {result: "Win", opponent: "Karim Abdel Gawad", score: "11-7, 11-5, 11-9"}
      ]
    else
      # Default mock data for other players
      [
        {result: "Win", opponent: "Player X", score: "11-8, 11-7, 11-9"},
        {result: "Loss", opponent: "Player Y", score: "9-11, 7-11, 11-9, 8-11"},
        {result: "Win", opponent: "Player Z", score: "11-7, 11-9, 11-8"}
      ]
    end
  end
  
  def generate_mock_analysis(player1, player2, player1_matches, player2_matches)
    # Calculate win percentages from mock matches
    p1_wins = player1_matches.count { |m| m[:result] == "Win" }
    p1_win_rate = (p1_wins.to_f / player1_matches.length * 100).round
    
    p2_wins = player2_matches.count { |m| m[:result] == "Win" }
    p2_win_rate = (p2_wins.to_f / player2_matches.length * 100).round
    
    # Calculate recent form factor
    recent_form = p1_win_rate - p2_win_rate
    
    # Factor in rankings
    ranking_factor = (player2.ranking - player1.ranking) * 5
    
    # Calculate confidence
    confidence = 50 + (recent_form / 2) + ranking_factor
    confidence = confidence.clamp(25, 75) # Keep it reasonable
    
    # Generate analysis text
    analysis = <<~ANALYSIS
      In this high-profile matchup between #{player1.name} (##{player1.ranking}, #{player1.country}) and #{player2.name} (##{player2.ranking}, #{player2.country}), we see two players with distinct styles and recent form trajectories.
      
      #{player1.name} has been #{p1_win_rate >= 66 ? "in excellent form" : p1_win_rate >= 33 ? "showing mixed results" : "struggling"} recently, with a #{p1_wins}-#{player1_matches.length - p1_wins} record in his last #{player1_matches.length} matches. #{player1_matches[0][:result] == "Win" ? "His recent win against #{player1_matches[0][:opponent]} shows his capability to perform under pressure." : "His recent loss to #{player1_matches[0][:opponent]} raises some concerns about his current form."}
      
      #{player2.name}, ranked ##{player2.ranking} in the world, has #{p2_win_rate >= 66 ? "been dominating" : p2_win_rate >= 33 ? "shown solid performances" : "faced some challenges"} with a #{p2_wins}-#{player2_matches.length - p2_wins} record recently. #{player2_matches[0][:result] == "Win" ? "Coming off a confidence-boosting win against #{player2_matches[0][:opponent]}" : "Coming off a tough loss against #{player2_matches[0][:opponent]}"}#{player2_matches[0][:result] == "Win" ? ", he will be looking to maintain momentum." : ", he will be eager to bounce back."}
      
      #{if player1.ranking < player2.ranking
        "The ranking advantage belongs to #{player1.name}, but #{player2.name}'s recent results suggest this could be closer than the rankings indicate."
      else
        "Despite being ranked lower, #{player1.name}'s playing style might trouble #{player2.name}, making this an intriguing contest."
      end}
      
      #{if player1_matches.any? { |m| m[:opponent] == player2.name }
        "Their recent head-to-head suggests #{player1_matches.find { |m| m[:opponent] == player2.name }[:result] == 'Win' ? "#{player1.name} has the psychological edge" : "#{player2.name} has the psychological edge"}."
      else
        "Their contrasting styles would make for a fascinating tactical battle on court."
      end}
    ANALYSIS
    
    [analysis.strip, confidence]
  end
end