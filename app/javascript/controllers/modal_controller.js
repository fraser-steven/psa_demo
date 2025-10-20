import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static values = {
    id: Number,
    name: String,
    ranking: Number,
    country: String,
    flag: String,
    winRate: { type: Number, default: 0 },
    bestTournament: String,
    playingStyle: String,
    recentForm: String
  }
  
  static targets = ["closeButton"]
  
  connect() {
    // Add a global variable to track the current modal controller instance
    window.currentModalController = this
    
    // Add event listener for close button
    const closeButton = document.querySelector('.close-button')
    if (closeButton) {
      closeButton.addEventListener('click', () => this.close())
    }
  }
  
  disconnect() {
    // Clean up global reference when controller is disconnected
    if (window.currentModalController === this) {
      window.currentModalController = null
    }
  }
  
  open(event) {
    event.preventDefault()
    
    // Update modal with player information
    document.getElementById("playerName").textContent = this.nameValue
    document.getElementById("playerRanking").textContent = this.rankingValue
    document.getElementById("playerCountry").textContent = `${this.countryValue} ${this.flagValue}`
    
    // Update stats from database values
    document.getElementById("playerWinRate").textContent = `${this.winRateValue}%`
    
    
    // Handle recent form indicators
    if (this.recentFormValue) {
      const formContainer = document.querySelector('.form-indicators')
      formContainer.innerHTML = '' // Clear existing indicators
      
      // Create new indicators based on the form string (e.g., "WWLWL")
      const formArray = this.recentFormValue.split('')
      formArray.forEach(result => {
        const indicator = document.createElement('span')
        indicator.className = `form-indicator ${result.toLowerCase() === 'w' ? 'win' : 'loss'}`
        indicator.textContent = result
        formContainer.appendChild(indicator)
      })
    }
    

    
    // Show the modal
    document.getElementById("playerModal").style.display = "block"
    
    // Add event listener for clicking outside modal
    document.addEventListener('click', this.outsideClickHandler)
  }
  
  close() {
    document.getElementById("playerModal").style.display = "none"
    document.removeEventListener('click', this.outsideClickHandler)
  }
  
  outsideClickHandler = (event) => {
    const modal = document.getElementById("playerModal")
    const modalContent = modal.querySelector('.modal-content')
    
    if (event.target === modal && event.target !== modalContent && !modalContent.contains(event.target)) {
      this.close()
    }
  }
}