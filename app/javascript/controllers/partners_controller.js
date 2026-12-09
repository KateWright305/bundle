import { Controller } from "@hotwired/stimulus"

// Connects to data-controller="partners"
// Shows the information card of the partner the user taps.
export default class extends Controller {
  static targets = ["button", "card"]

  // Tap on a logo: select it and show its card, hide the other cards
  select(event) {
    const selectedIndex = this.buttonTargets.indexOf(event.currentTarget)

    this.buttonTargets.forEach((button, index) => {
      const isSelected = index === selectedIndex
      button.classList.toggle("is-selected", isSelected)
      button.setAttribute("aria-pressed", isSelected)
    })

    this.cardTargets.forEach((card, index) => {
      card.hidden = index !== selectedIndex
    })
  }
}
