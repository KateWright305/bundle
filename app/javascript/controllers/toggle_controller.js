import { Controller } from "@hotwired/stimulus"

// Connects to data-controller="toggle"
// Switches between two parts of the page: the item details and the edit form.
export default class extends Controller {
  static targets = ["details", "form"]

  // pencil button (or "Add details"): hide the details, show the form
  show() {
    this.detailsTarget.hidden = true
    this.formTarget.hidden = false
  }

  // "Cancel" button: hide the form, show the details again
  hide() {
    this.formTarget.hidden = true
    this.detailsTarget.hidden = false
  }
}
