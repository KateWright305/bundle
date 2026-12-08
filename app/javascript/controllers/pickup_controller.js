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
      // From tomorrow: a collection cannot be booked for today
      minDate: new Date().fp_incr(1),
      dateFormat: "Y-m-d",

      disable: [
        function(date) {
          // Sunday = 0, Friday = 5
          return date.getDay() !== 0 && date.getDay() !== 5
        }
      ]
    })
  }
}
