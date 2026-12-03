import { Controller } from "@hotwired/stimulus"
import flatpickr from "flatpickr"

export default class extends Controller {
  connect() {
    this.initializeCalendar()
  }

  disconnect() {
    if (this.calendar) {
      this.calendar.destroy()
    }
  }

  initializeCalendar() {
    const dateInput = this.element.querySelector("#collection_date")

    if (!dateInput) return

    this.calendar = flatpickr(dateInput, {
      minDate: "today",
      dateFormat: "Y-m-d",

      disable: [
        function(date) {
          // Monday = 1, Friday = 5
          return date.getDay() !== 1 && date.getDay() !== 5
        }
      ]
    })
  }
}
