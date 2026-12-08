import { Controller } from "@hotwired/stimulus"

// Connects to data-controller="address-autocomplete"
export default class extends Controller {
  // search: the field the user types in (not saved)
  // address and postalCode: readonly fields, filled only by choosing a suggestion
  static targets = ["search", "address", "postalCode", "results"]
  static values = { apiKey: String }

  search() {
    const query = this.searchTarget.value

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
        this.resultsTarget.innerHTML = ""

        // If the API key is wrong, Geoapify sends an error instead of results
        if (!data.results) {
          console.error("Geoapify error:", data)
          return
        }

        data.results.forEach((result) => {
          // type="button" so that clicking it does not submit the form
          const item = document.createElement("button")
          item.type = "button"
          item.classList.add("list-group-item", "list-group-item-action")
          item.textContent = result.formatted

          // Keep the values we need, to use them when the user clicks
          item.dataset.address = result.address_line1
          item.dataset.postalCode = result.postcode || ""
          item.dataset.action = "click->address-autocomplete#select"

          this.resultsTarget.appendChild(item)
        })
      })
  }

  select(event) {
    const item = event.currentTarget

    // Copy the chosen address into the readonly fields
    this.addressTarget.value = item.dataset.address
    this.postalCodeTarget.value = item.dataset.postalCode

    // Empty the search field and hide the suggestions
    this.searchTarget.value = ""
    this.resultsTarget.innerHTML = ""
  }
}
