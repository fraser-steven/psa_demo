module ApplicationHelper
    def country_flag_emoji(country)
      case country&.downcase
      when "egypt"
        "🇪🇬"
      when "peru"
        "🇵🇪"
      when "new zealand"
        "🇳🇿"
      when "england"
        "🏴󠁧󠁢󠁥󠁮󠁧󠁿"
      when "united kingdom", "uk", "great britain"
        "🇬🇧"
      when "usa", "united states", "united states of america"
        "🇺🇸"
      when "france"
        "🇫🇷"
      when "spain"
        "🇪🇸"
      when "wales"
        "🏴󠁧󠁢󠁷󠁬󠁳󠁿"
      when "scotland"
        "🏴󠁧󠁢󠁳󠁣󠁴󠁿"
      when "india"
        "🇮🇳"
      when "malaysia"
        "🇲🇾"
      when "mexico"
        "🇲🇽"
      when "switzerland"
        "🇨🇭"
      when "qatar"
        "🇶🇦" 
      when "japan"
        "🇯🇵"
      when "belgium"
        "🇧🇪"
      else
        "" # Return empty string if country not found
      end
    end
    def current_page?(path)
      request.path == path
    end
  end