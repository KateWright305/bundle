import { Controller } from "@hotwired/stimulus"

// Connects to data-controller="reveal"
export default class extends Controller {
  static targets = ["analysis"]

  show(event) {
    event.preventDefault()
    this.analysisTargets.forEach((target) => target.classList.remove("d-none"))
  }
}
