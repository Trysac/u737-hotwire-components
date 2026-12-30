import { Controller } from "@hotwired/stimulus"

// Shows the panel of the selected tab and moves between the tabs with the keyboard.
export default class extends Controller {
  static targets = ["tab", "panel"]

  select(event) {
    this.show(this.tabTargets.indexOf(event.currentTarget))
  }

  move(event) {
    const count = this.tabTargets.length
    const current = this.tabTargets.indexOf(event.currentTarget)
    const next = {
      ArrowRight: (current + 1) % count,
      ArrowLeft: (current - 1 + count) % count,
      Home: 0,
      End: count - 1,
    }[event.key]
    if (next === undefined) return

    event.preventDefault()
    this.show(next)
    this.tabTargets[next].focus()
  }

  show(selected) {
    this.tabTargets.forEach((tab, index) => {
      tab.setAttribute("aria-selected", String(index === selected))
      tab.tabIndex = index === selected ? 0 : -1
    })
    this.panelTargets.forEach((panel, index) => {
      panel.hidden = index !== selected
    })
  }
}
