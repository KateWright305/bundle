import { Controller } from "@hotwired/stimulus"
import TomSelect from "tom-select"

// Connects to data-controller="tom-select"
// Put it on a <select multiple>: it becomes a dropdown where you can type to search,
// and each chosen option shows as a small tag with an × to remove it.
export default class extends Controller {
  // Runs when the <select> appears on the page
  connect() {
    // this.element is the <select> that has data-controller="tom-select".
    // remove_button: adds the × on each chosen option.
    this.tomSelect = new TomSelect(this.element, {
      plugins: ["remove_button"],
      placeholder: "Type to search..."
    })
  }

  // Runs when the <select> leaves the page (for example when Turbo changes page).
  // destroy() removes the dropdown, so it is not built twice if we come back.
  disconnect() {
    this.tomSelect.destroy()
  }
}
