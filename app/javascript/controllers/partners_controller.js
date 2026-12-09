import { Controller } from "@hotwired/stimulus"

// Connects to data-controller="partners"
// Shows the information card of the partner the user taps.
export default class extends Controller {
  static targets = ["button", "card"]

  connect() {
    this.pointTriangles()
  }

  // Tap on a logo: select it and show its card, hide the other cards
  select(event) {
    const selectedIndex = this.buttonTargets.indexOf(event.currentTarget)

    this.buttonTargets.forEach((button, index) => {
      const isSelected = index === selectedIndex
      button.classList.toggle("is-selected", isSelected)
      button.setAttribute("aria-pressed", isSelected)
    })

    this.cardTargets.forEach((card, index) => {
      card.classList.toggle("is-selected", index === selectedIndex)
    })

    // With more than 3 partners the row scrolls: bring the chosen logo into view
    event.currentTarget.scrollIntoView({ behavior: "smooth", block: "nearest", inline: "center" })
  }

  // Moves each card's triangle under its own logo.
  // Called at the start, when the window is resized and when the row of logos is scrolled.
  pointTriangles() {
    this.cardTargets.forEach((card, index) => {
      const cardLeft = card.getBoundingClientRect().left
      const button = this.buttonTargets[index].getBoundingClientRect()
      const centre = button.left + button.width / 2 - cardLeft
      card.style.setProperty("--triangle-left", `${centre}px`)
    })
  }
}
