import flatpickr from "flatpickr"
import "flatpickr/dist/flatpickr.min.css"

document.addEventListener("turbo:load", () => {
  const dateInput = document.querySelector("#collection_date")

  if (!dateInput || dateInput._flatpickr) return

  flatpickr(dateInput, {
    minDate: "today",
    dateFormat: "Y-m-d",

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
})
