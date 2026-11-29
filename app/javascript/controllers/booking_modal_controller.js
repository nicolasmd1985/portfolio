import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["dialog", "iframe", "loader"]
  static values = { embedUrl: String }

  open(event) {
    if (event) event.preventDefault()
    if (!this.hasDialogTarget) return

    if (this.hasIframeTarget && !this.iframeTarget.getAttribute("src")) {
      this.iframeTarget.setAttribute("src", this.embedUrlValue)
    }

    if (typeof this.dialogTarget.showModal === "function") {
      this.dialogTarget.showModal()
    } else {
      this.dialogTarget.setAttribute("open", "")
    }
    document.body.classList.add("overflow-hidden")
  }

  close() {
    if (!this.hasDialogTarget) return
    if (typeof this.dialogTarget.close === "function") {
      this.dialogTarget.close()
    } else {
      this.dialogTarget.removeAttribute("open")
    }
    document.body.classList.remove("overflow-hidden")
  }

  backdropClick(event) {
    if (event.target === this.dialogTarget) {
      this.close()
    }
  }

  frameLoaded() {
    if (this.hasLoaderTarget) {
      this.loaderTarget.classList.add("hidden")
    }
  }

  disconnect() {
    document.body.classList.remove("overflow-hidden")
  }
}
