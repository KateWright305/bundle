import { Controller } from "@hotwired/stimulus"

// Connects to data-controller="address-autocomplete"
export default class extends Controller {
  // search: the field the user types in (not saved)
  // address and postalCode: readonly fields, filled only by choosing a suggestion
  // selected: the chosen address shown as one line of text, hidden until a suggestion is chosen
  static targets = ["search", "address", "postalCode", "results", "selected"]
  // fullAddress: true on the sign up page, where the whole address is saved in one field.
  // It is false by default, so the pickup pages keep street and postal code in two fields.
  static values = { apiKey: String, fullAddress: Boolean }

  search() {
    const query = this.searchTarget.value

    // Every search gets a number. A slow answer from an older search must not
    // fill the list again after the user has typed more or chosen an address.
    this.searchNumber = (this.searchNumber || 0) + 1
    const thisSearchNumber = this.searchNumber

    // Wait until the user has typed at least 3 characters
    if (query.length < 3) {
      this.resultsTarget.innerHTML = ""
      return
    }

    // Only search inside a rectangle around the island of Montreal
    // (west longitude, south latitude, east longitude, north latitude)
    const montrealArea = "rect:-73.98,45.40,-73.47,45.71"

    const url = `https://api.geoapify.com/v1/geocode/autocomplete?text=${encodeURIComponent(query)}&filter=${montrealArea}&format=json&apiKey=${this.apiKeyValue}`

    fetch(url, { headers: { "Accept": "application/json" } })
      .then(response => response.json())
      .then((data) => {
        // A newer search (or a chosen address) came after this one: ignore this answer
        if (thisSearchNumber !== this.searchNumber) return

        this.resultsTarget.innerHTML = ""

        // If the API key is wrong, Geoapify sends an error instead of results
        if (!data.results) {
          console.error("Geoapify error:", data)
          return
        }

        data.results.forEach((result) => {
          // A pickup needs a postal code, so we only show addresses that have one
          if (!result.postcode) return

          // type="button" so that clicking it does not submit the form
          const item = document.createElement("button")
          item.type = "button"
          item.classList.add("list-group-item", "list-group-item-action")
          item.textContent = result.formatted

          // Keep the values we need, to use them when the user clicks
          item.dataset.address = result.address_line1
          item.dataset.formatted = result.formatted
          item.dataset.postalCode = result.postcode || ""
          item.dataset.postalCode = result.postcode
          item.dataset.action = "click->address-autocomplete#select"

          this.resultsTarget.appendChild(item)
        })
      })
  }

  select(event) {
    const item = event.currentTarget

    // Copy the chosen address into the readonly fields.
    // Full address (sign up page): "2440 Rue Fleury Est, Montreal, QC H2B 1L3, Canada"
    // Otherwise (pickup pages): only the street, "2440 Rue Fleury Est"
    if (this.fullAddressValue) {
      this.addressTarget.value = item.dataset.formatted
    } else {
      this.addressTarget.value = item.dataset.address
    }

    // Only the pickup pages have a postal code field
    if (this.hasPostalCodeTarget) {
      this.postalCodeTarget.value = item.dataset.postalCode
    }

    // Show the chosen address under the search field, as one line.
    // Full address (sign up page): the whole address. Otherwise: "street, postal code".
    // hasSelectedTarget is false on pages without a "selected" target (the edit page for now),
    // so we only use selectedTarget when it exists.
    if (this.hasSelectedTarget) {
      if (this.fullAddressValue) {
        this.selectedTarget.textContent = item.dataset.formatted
      } else {
        this.selectedTarget.textContent = `${item.dataset.address}, ${item.dataset.postalCode}`
      }
      this.selectedTarget.classList.remove("d-none")
    }

    // Choosing an address ends the search: answers still on their way must be ignored
    this.searchNumber = (this.searchNumber || 0) + 1

    // Empty the search field and hide the suggestions
    this.searchTarget.value = ""
    this.resultsTarget.innerHTML = ""
  }
}
