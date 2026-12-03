console.log("COLLECT.JS IS LOADED");
function initializeDatePicker() {
  const dateInput = document.querySelector("#collection_date")

  if (!dateInput || dateInput._flatpickr) return

  flatpickr(dateInput, {
    minDate: "today",
    dateFormat: "Y-m-d",
    disableMobile: false,

    disable: [
      function(date) {
        // 1 = Monday, 5 = Friday
        return date.getDay() !== 1 && date.getDay() !== 5
      }
    ],

    locale: {
      firstDayOfWeek: 1
    }
  })
}

document.addEventListener("turbo:load", initializeDatePicker)
document.addEventListener("DOMContentLoaded", initializeDatePicker)
