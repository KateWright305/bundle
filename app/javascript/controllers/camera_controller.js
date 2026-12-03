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

      const dataTransfer = new DataTransfer()
      for (const existingFile of this.inputTarget.files) {
        dataTransfer.items.add(existingFile)
      }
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
    const count = this.inputTarget.files.length

    if (count === 0) {
      this.statusTarget.textContent = ""
      this.startButtonTarget.textContent = "Take photo"
    } else if (count === 1) {
      this.statusTarget.textContent = "1 photo ready"
      this.startButtonTarget.textContent = "Add another image"
    } else {
      this.statusTarget.textContent = `${count} photos ready`
      this.startButtonTarget.textContent = "Add another image"
    }
  }

  disconnect() {
    this.stop()
  }
}
