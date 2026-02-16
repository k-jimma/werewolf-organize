import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["dialog"]

  connect() {
    this.handleBackdropClick = (event) => {
      if (event.target === this.dialogTarget) {
        this.dialogTarget.close()
      }
    }
    this.dialogTarget.addEventListener("click", this.handleBackdropClick)
  }

  disconnect() {
    if (this.handleBackdropClick) {
      this.dialogTarget.removeEventListener("click", this.handleBackdropClick)
    }
  }

  open() {
    this.dialogTarget.showModal()
  }

  close() {
    if (this.dialogTarget.open) {
      this.dialogTarget.close()
    }
  }
}
