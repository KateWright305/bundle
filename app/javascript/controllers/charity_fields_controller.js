import { Controller } from "@hotwired/stimulus"

// Connects to data-controller="charity-fields"
// On the sign up form: shows the charity fields only when "An organisation" is checked,
// hides the donor-only fields (first name) for organisations,
// and changes the text of the submit button.
export default class extends Controller {
  // fields: the organisation fields. donorFields: the fields only donors fill in (first name).
  static targets = ["role", "fields", "donorFields", "button"]
  static values = { donorText: String, charityText: String }

  // Runs when the page loads, so the form starts in the right state
  // (for example after a failed submit with "A charity" checked).
  connect() {
    this.update()
  }

  // Runs every time a role radio button changes
  update() {
    // roleTargets: the two radio buttons. We look for the checked one.
    const checked = this.roleTargets.find((radio) => radio.checked)
    const isCharity = checked !== undefined && checked.value === "charity"

    // hidden: the charity fields are not shown.
    // disabled: the browser does not send them with the form,
    // so a donor never sends charity information.
    this.fieldsTarget.hidden = !isCharity
    this.fieldsTarget.disabled = !isCharity

    // The opposite for the donor-only fields: hidden and not sent for an organisation
    // (its first name is the organisation name, set by the model).
    this.donorFieldsTarget.hidden = isCharity
    this.donorFieldsTarget.disabled = isCharity

    this.buttonTarget.value = isCharity ? this.charityTextValue : this.donorTextValue
  }
}
