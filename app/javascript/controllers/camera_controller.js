import { Controller } from "@hotwired/stimulus"

// Connects to data-controller="camera"
export default class extends Controller {
  static targets = ["video", "input", "startButton", "captureButton", "status"]

  async start() {
    try {
      this.stream = await navigator.mediaDevices.getUserMedia({
        video: { facingMode: "environment" }
      })
    } catch (error) {
      alert("Camera not available")
      return
    }

    this.videoTarget.srcObject = this.stream
    this.videoTarget.classList.remove("d-none")
    this.captureButtonTarget.classList.remove("d-none")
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

      this.stop()
      this.updateStatus()
    }, "image/jpeg")
  }

  stop() {
    if (this.stream) {
      this.stream.getTracks().forEach((track) => track.stop())
      this.stream = null
    }
    this.videoTarget.classList.add("d-none")
    this.captureButtonTarget.classList.add("d-none")
    this.startButtonTarget.classList.remove("d-none")
  }

  updateStatus() {
    // One photo per item for now
    if (this.inputTarget.files.length === 0) {
      this.statusTarget.textContent = ""
      this.startButtonTarget.textContent = "Take photo"
    } else {
      this.statusTarget.textContent = "1 photo ready"
      this.startButtonTarget.textContent = "Retake photo"
    }
  }

  disconnect() {
    this.stop()
  }
}
