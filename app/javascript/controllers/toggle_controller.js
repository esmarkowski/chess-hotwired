import { Controller } from "@hotwired/stimulus"

// Generic toggle controller that shows/hides paired elements
export default class extends Controller {
  static targets = ["on", "off"]
  static values = {
    start: { type: String, default: "on" } // Which state to start in: "on" or "off"
  }

  connect() {
    // Initialize based on start value
    this.updateVisibility()
  }

  toggle() {
    // Flip the start value
    this.startValue = this.startValue === "on" ? "off" : "on"
    this.updateVisibility()
  }

  updateVisibility() {
    const isOn = this.startValue === "on"
    
    // Show/hide "on" targets
    this.onTargets.forEach(el => {
      if (isOn) {
        el.classList.remove("hidden")
      } else {
        el.classList.add("hidden")
      }
    })
    
    // Show/hide "off" targets (opposite of "on")
    this.offTargets.forEach(el => {
      if (isOn) {
        el.classList.add("hidden")
      } else {
        el.classList.remove("hidden")
      }
    })
  }
}
