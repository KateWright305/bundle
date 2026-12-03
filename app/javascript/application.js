// Configure your import map in config/importmap.rb. Read more: https://github.com/rails/importmap-rails
import "@hotwired/turbo-rails"
import "controllers"
import "@popperjs/core"
import "bootstrap"

import flatpickr from "flatpickr"

function initializeDatePicker() {
  const dateInput = document.querySelector("#collection_date")

  if (!dateInput || dateInput._flatpickr) return

  flatpickr(dateInput, {
    minDate: "today",
    dateFormat: "Y-m-d",
    disableMobile: true,

    disable: [
      function(date) {
        // 0 = Sunday, 5 = Friday
        return date.getDay() !== 0 && date.getDay() !== 5
      }
    ],

    locale: {
      firstDayOfWeek: 1
    }
  })
}

document.addEventListener("turbo:load", initializeDatePicker)
document.addEventListener("DOMContentLoaded", initializeDatePicker)
