import { Controller } from "@hotwired/stimulus"

// Removes the message.
export default class extends Controller {
  dismiss() {
    this.element.remove()
  }
}
