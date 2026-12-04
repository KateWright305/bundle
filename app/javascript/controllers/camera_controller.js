import { Controller } from "@hotwired/stimulus"

// Connects to data-controller="camera"
export default class extends Controller {
  static targets = ["video", "input", "startButton", "captureButton", "cancelButton", "status", "preview", "submitButton"]

  async start() {
    try {
      this.stream = await navigator.mediaDevices.getUserMedia({
        video: { facingMode: "environment" }
      })
    } catch (error) {
      alert("Camera not available")
      return
    }

    // Hide the old preview while the camera is open
    this.previewTarget.classList.add("d-none")

    this.videoTarget.srcObject = this.stream
    this.videoTarget.classList.remove("d-none")
    this.captureButtonTarget.classList.remove("d-none")
    this.cancelButtonTarget.classList.remove("d-none")
    this.startButtonTarget.classList.add("d-none")
  }

  capture() {
    const canvas = document.createElement("canvas")
    canvas.width = this.videoTarget.videoWidth
    canvas.height = this.videoTarget.videoHeight
    canvas.getContext("2d").drawImage(this.videoTarget, 0, 0)

    canvas.toBlob((blob) => {
      const file = new File([blob], `photo-${Date.now()}.jpg`, { type: "image/jpeg" })

      // For now, only one photo per item: the new photo replaces any selected file.
      const dataTransfer = new DataTransfer()
      dataTransfer.items.add(file)
      this.inputTarget.files = dataTransfer.files

      // The photo comes from the camera
      this.photoFromCamera = true

      this.stop()
      this.updateStatus()
    }, "image/jpeg")
  }

  // Close the camera without taking a photo
  cancel() {
    this.stop()
    // Show the previous photo again, if there was one
    this.updateStatus()
  }

  // Called when the user chooses a file with the upload field
  fileUploaded() {
    // The photo comes from an upload, not from the camera
    this.photoFromCamera = false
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
    this.startButtonTarget.classList.remove("d-none")
  }

  updateStatus() {
    const file = this.inputTarget.files[0]

    // No photo: hide the preview and the Add item button
    if (file === undefined) {
      this.statusTarget.textContent = ""
      this.startButtonTarget.textContent = "Take photo"
      this.previewTarget.classList.add("d-none")
      this.submitButtonTarget.classList.add("d-none")
      return
    }

    // Show the photo before it is added
    this.previewTarget.src = URL.createObjectURL(file)
    this.previewTarget.classList.remove("d-none")

    // Show the Add item button now that there is a photo
    this.submitButtonTarget.classList.remove("d-none")

    this.statusTarget.textContent = "1 photo ready"

    // Only say "Retake photo" if the photo was taken with the camera
    if (this.photoFromCamera) {
      this.startButtonTarget.textContent = "Retake photo"
    } else {
      this.startButtonTarget.textContent = "Take photo"
    }
  }

  disconnect() {
    this.stop()
  }
}
