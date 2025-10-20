import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["tab", "content"]
  
  connect() {
    // Make sure the first tab is active on load
    this.switchToTab("mens")
  }
  
  switchTab(event) {
    const tabId = event.currentTarget.dataset.tabId
    this.switchToTab(tabId)
  }
  
  switchToTab(tabId) {
    // Update tab buttons
    this.tabTargets.forEach(tab => {
      if (tab.dataset.tabId === tabId) {
        tab.classList.add("active")
      } else {
        tab.classList.remove("active")
      }
    })
    
    // Update tab content
    this.contentTargets.forEach(content => {
      if (content.dataset.tabId === tabId) {
        content.classList.add("active")
      } else {
        content.classList.remove("active")
      }
    })
  }
}