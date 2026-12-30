import { Controller } from "@hotwired/stimulus"

// Opens the dialog when the page asks for it and closes it from the button, the backdrop and
// before Turbo keeps a copy of the page.
export default class extends Controller {
  static values = { open: Boolean }

  connect() {
    if (this.openValue && !this.element.open) this.element.showModal()
  }

  close() {
    this.openValue = false
    if (this.element.open) this.element.close()
  }

  // A click on the backdrop has the dialog as its target and is outside its box.
  backdrop(event) {
    if (event.target !== this.element) return
    const box = this.element.getBoundingClientRect()
    const inside =
      event.clientX >= box.left && event.clientX <= box.right && event.clientY >= box.top && event.clientY <= box.bottom
    if (!inside) this.close()
  }
}
