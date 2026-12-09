import { Controller } from "@hotwired/stimulus"

// Connects to data-controller="logo-preview"
// On the sign up page: shows the logo the user just chose, before the form is sent.
export default class extends Controller {
  // input: the file field (hidden). image: the <img> where the preview is shown.
  // button: the label that opens the file picker. Its text changes once a logo is chosen.
  static targets = ["input", "image", "button"]

  // Runs every time the user chooses (or removes) a file
  show() {
    // files is the list of chosen files. A logo is one file, so we take the first.
    const file = this.inputTarget.files[0]

    if (file) {
      // createObjectURL makes a temporary address for the file on the user's computer.
      // Nothing is uploaded yet: the file is only sent when the form is submitted.
      this.imageTarget.src = URL.createObjectURL(file)
      this.imageTarget.classList.remove("d-none")
      this.buttonTarget.textContent = "Change logo"
    } else {
      // No file chosen any more: hide the preview again
      this.imageTarget.removeAttribute("src")
      this.imageTarget.classList.add("d-none")
      this.buttonTarget.textContent = "Choose logo"
    }
  }
}
