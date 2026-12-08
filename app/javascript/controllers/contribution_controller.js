import { Controller } from "@hotwired/stimulus"

// The amount can never go below $2
const MINIMUM = 2

// Connects to data-controller="contribution"
// Lets the user choose the contribution amount with the − and + buttons, or by typing it.
export default class extends Controller {
  // amount: the field in the middle, where the amount is shown and can be typed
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

  // The user types in the field (called at each key).
  // Only a whole number of at least the minimum changes the amount,
  // so the user can empty the field for a moment while typing.
  type() {
    const typed = parseInt(this.amountTarget.value, 10)

    if (typed >= MINIMUM) {
      this.amountValue = typed
    }
  }

  // The user leaves the field: an empty or too small amount goes back to the minimum
  check() {
    const typed = parseInt(this.amountTarget.value, 10)

    if (isNaN(typed) || typed < MINIMUM) {
      this.amountValue = MINIMUM
      // Also written here: if the amount was already the minimum, amountValueChanged is not called
      this.amountTarget.value = MINIMUM
    }
  }

  // Stimulus calls this method by itself each time amountValue changes
  // (and once when the page loads), so the page always shows the current amount.
  amountValueChanged() {
    // Only rewrites the field when it shows another number, so the cursor doesn't jump while typing
    if (parseInt(this.amountTarget.value, 10) !== this.amountValue) {
      this.amountTarget.value = this.amountValue
    }
    this.buttonTarget.textContent = `Contribute $${this.amountValue} CAD`
  }
}
