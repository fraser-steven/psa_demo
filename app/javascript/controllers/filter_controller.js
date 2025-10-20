import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["tableRow", "top5Button", "allButton"]
  
  connect() {
    // Initialize with "All Players" selected
    this.showAll()
  }
  
  filterTop5() {
    // Show only top 5 players
    this.tableRowTargets.forEach((row, index) => {
      if (index < 5) {
        row.style.display = ""
      } else {
        row.style.display = "none"
      }
    })
    
    // Update button states
    this.top5ButtonTarget.classList.add("active")
    this.allButtonTarget.classList.remove("active")
  }
  
  showAll() {
    // Show all players
    this.tableRowTargets.forEach(row => {
      row.style.display = ""
    })
    
    // Update button states
    this.top5ButtonTarget.classList.remove("active")
    this.allButtonTarget.classList.add("active")
  }
}