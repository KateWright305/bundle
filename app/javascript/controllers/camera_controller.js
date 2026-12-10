import { Controller } from "@hotwired/stimulus"
import Swal from "sweetalert2"

export default class extends Controller {
  static targets = ["choice", "input", "video", "captureButton", "cancelButton", "previewBox", "preview", "submitButton"]

  async start() {
    // On a phone or tablet (touch screen): open the phone's own camera app.
    // capture="environment" asks for the back camera.
    // We remove it just after, so the file field can still open the photo gallery.
    if (window.matchMedia("(pointer: coarse)").matches) {
      this.inputTarget.setAttribute("capture", "environment")
      this.inputTarget.click()
      this.inputTarget.removeAttribute("capture")
      return
    }

    try {
      this.stream = await navigator.mediaDevices.getUserMedia({
        video: { facingMode: "environment" }
      })
    } catch (error) {
      Swal.fire({
        title: "Camera not available",
        text: "Please allow camera access or upload an image instead.",
        icon: "error",
        iconColor: "#244D3B",
        background: "#F8F4E9",
        confirmButtonColor: "#244D3B"
      })
      return
    }

    this.choiceTarget.classList.add("d-none")

    this.videoTarget.srcObject = this.stream
    this.videoTarget.classList.remove("d-none")
    this.captureButtonTarget.classList.remove("d-none")
    this.cancelButtonTarget.classList.remove("d-none")
  }

  capture() {
    const canvas = document.createElement("canvas")
    canvas.width = this.videoTarget.videoWidth
    canvas.height = this.videoTarget.videoHeight
    canvas.getContext("2d").drawImage(this.videoTarget, 0, 0)

    canvas.toBlob((blob) => {
      const file = new File([blob], `photo-${Date.now()}.jpg`, { type: "image/jpeg" })

      const dataTransfer = new DataTransfer()
      dataTransfer.items.add(file)
      this.inputTarget.files = dataTransfer.files

      this.stop()
      this.updateStatus()
    }, "image/jpeg")
  }


  cancel() {
    this.stop()
    this.updateStatus()
  }


  removePhoto() {
    this.inputTarget.value = ""
    this.updateStatus()
  }

  stop() {
    if (this.stream) {
      this.stream.getTracks().forEach((track) => track.stop())
      this.stream = null
    }
    this.videoTarget.classList.add("d-none")
    this.captureButtonTarget.classList.add("d-none")
    this.cancelButtonTarget.classList.add("d-none")
  }

  updateStatus() {
    let file = this.inputTarget.files[0]

    // Cloudinary refuses photos bigger than 10 MB
    if (file !== undefined && file.size > 10 * 1024 * 1024) {
      Swal.fire({
        title: "Photo too large",
        text: "Please choose a photo smaller than 10 MB.",
        icon: "warning",
        iconColor: "#244D3B",
        background: "#F8F4E9",
        confirmButtonColor: "#244D3B"
      })
      this.inputTarget.value = ""
      file = undefined
    }

    if (file === undefined) {
      this.choiceTarget.classList.remove("d-none")
      this.previewBoxTarget.classList.add("d-none")
      this.submitButtonTarget.classList.add("d-none")
      return
    }

    this.choiceTarget.classList.add("d-none")
    this.previewTarget.src = URL.createObjectURL(file)
    this.previewBoxTarget.classList.remove("d-none")
    this.submitButtonTarget.classList.remove("d-none")
  }

  disconnect() {
    this.stop()
  }
}
