class Player < ApplicationRecord
    validates :name, presence: true
    validates :ranking, numericality: { only_integer: true }
  
    scope :search, ->(query) {
      where("name ILIKE ? OR country ILIKE ?", "%#{query}%", "%#{query}%")
    }
  end