import { Controller } from "@hotwired/stimulus"

// Tells screen readers that a page was added to the list.
export default class extends Controller {
  static targets = ["status", "page"]
  static values = { message: String }

  // Other frames inside the list, such as an inline edit, also send this event.
  announce(event) {
    if (!this.pageTargets.includes(event.target)) return

    this.statusTarget.textContent = ""
    requestAnimationFrame(() => {
      this.statusTarget.textContent = this.messageValue
    })
  }
}
