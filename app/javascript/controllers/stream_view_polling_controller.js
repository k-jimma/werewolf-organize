import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["container"]
  static values = {
    interval: { type: Number, default: 2000 },
    url: String
  }

  connect() {
    if (!this.hasContainerTarget || !this.hasUrlValue) return

    this.lastHtml = this.containerTarget.innerHTML
    this.startPolling()
  }

  disconnect() {
    this.stopPolling()
  }

  startPolling() {
    this.stopPolling()
    this.poll()
    this.timer = window.setInterval(() => this.poll(), this.intervalValue)
  }

  stopPolling() {
    if (!this.timer) return

    window.clearInterval(this.timer)
    this.timer = null
  }

  async poll() {
    try {
      const response = await fetch(this.urlValue, {
        headers: {
          Accept: "text/html"
        },
        credentials: "same-origin"
      })

      if (!response.ok) return

      const html = await response.text()
      if (html === this.lastHtml) return

      this.containerTarget.innerHTML = html
      this.lastHtml = html
    } catch (_error) {
      // Keep the current view visible when a polling request temporarily fails.
    }
  }
}
