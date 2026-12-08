// Configure your import map in config/importmap.rb. Read more: https://github.com/rails/importmap-rails
import "@hotwired/turbo-rails"
import "controllers"
import "@popperjs/core"
import "bootstrap"
import "flatpickr"
import Swal from "sweetalert2"

Turbo.config.forms.confirm = (message) => {
  return Swal.fire({
    title: message,
    icon: "warning",
    showCancelButton: true,
    confirmButtonText: "Yes, remove",
    cancelButtonText: "Cancel",
    confirmButtonColor: "#244D3B",
    cancelButtonColor: "#6c757d"
  }).then((result) => result.isConfirmed)
}
