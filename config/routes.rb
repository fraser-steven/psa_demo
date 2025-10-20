Rails.application.routes.draw do
  root "players#index"
  resources :players, only: [:index, :show]

  resources :comparisons, only: [:new, :create]
  post "compare_players", to: "comparisons#create", as: "compare_players"
end