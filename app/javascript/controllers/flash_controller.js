import { Controller } from "@hotwired/stimulus"

// Auto-dismiss flash messages after a delay
export default class extends Controller {
  static values = {
    delay: { type: Number, default: 3000 } // 3 seconds default
  }

  connect() {
    this.timeout = setTimeout(() => {
      this.dismiss()
    }, this.delayValue)
  }

  disconnect() {
    if (this.timeout) {
      clearTimeout(this.timeout)
    }
  }

  dismiss() {
    // Fade out with transition
    this.element.style.transition = 'opacity 300ms ease-out'
    this.element.style.opacity = '0'
    
    // Remove from DOM after fade completes
    setTimeout(() => {
      this.element.remove()
    }, 300)
  }
}
