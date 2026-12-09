// Configure your import map in config/importmap.rb. Read more: https://github.com/rails/importmap-rails
import "@hotwired/turbo-rails"
import "controllers"
import "@popperjs/core"
import "bootstrap"
import "flatpickr"
import Swal from "sweetalert2"

// All the confirmation pop-ups (data-turbo-confirm) use SweetAlert2.
// A long message is split after the first "?": the question is the title,
// the rest is a smaller text under it.
Turbo.config.forms.confirm = (message) => {
  const splitAt = message.indexOf("?")
  let title = message
  let text = ""

  if (splitAt !== -1) {
    title = message.slice(0, splitAt + 1)
    text = message.slice(splitAt + 1).trim()
  }

  return Swal.fire({
    title: title,
    text: text,
    icon: "warning",
    iconColor: "#244D3B", // forest green, like the "Yes" button
    background: "#F8F4E9", // cream, like the pages
    showCancelButton: true,
    confirmButtonText: "Yes",
    cancelButtonText: "No",
    confirmButtonColor: "#244D3B",
    cancelButtonColor: "#6c757d"
  }).then((result) => result.isConfirmed)
}
