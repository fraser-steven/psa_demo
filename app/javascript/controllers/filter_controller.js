import { Controller } from "@hotwired/stimulus"

// Connects to data-controller="filter"
export default class extends Controller {
  static targets = ["tableRow"]

  filterTop5() {
    this.tableRowTargets.forEach((row, index) => {
      row.style.display = index < 5 ? "" : "none"
    })
  }

  showAll() {
    this.tableRowTargets.forEach((row) => row.style.display = "")
  }
}