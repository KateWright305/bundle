import { Controller } from "@hotwired/stimulus"

// The amount can never go below $2
const MINIMUM = 2

// Connects to data-controller="contribution"
// Lets the user choose the contribution amount with the − and + buttons.
export default class extends Controller {
  // amount: the amount shown in the middle
  // button: the "Contribute $... CAD" button, whose text follows the amount
  static targets = ["amount", "button"]

  // amount: the starting amount, calculated by the controller (PickupsController#show)
  static values = { amount: Number }

  // "−" button: $1 less, but never under the minimum
  decrease() {
    if (this.amountValue > MINIMUM) {
      this.amountValue = this.amountValue - 1
    }
  }

  // "+" button: $1 more
  increase() {
    this.amountValue = this.amountValue + 1
  }

  // Stimulus calls this method by itself each time amountValue changes
  // (and once when the page loads), so the page always shows the current amount.
  amountValueChanged() {
    this.amountTarget.textContent = `$${this.amountValue}`
    this.buttonTarget.textContent = `Contribute $${this.amountValue} CAD`
  }
}
