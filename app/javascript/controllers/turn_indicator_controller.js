import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["indicator"]
  static values = {
    side: String
  }

  connect() {
    this.previousSide = this.sideValue
  }

  sideValueChanged() {
    // When the side changes (turn updates), bounce the indicator
    if (this.previousSide && this.previousSide !== this.sideValue && this.hasIndicatorTarget) {
      this.bounceIndicator()
    }
    this.previousSide = this.sideValue
  }

  bounceIndicator() {
    // Add bounce animation
    this.indicatorTarget.classList.add("fa-bounce")
    this.indicatorTarget.style.setProperty("--fa-animation-iteration-count", "2")
    
    // Remove animation after it completes (2 bounces at 1s per bounce = 2s)
    setTimeout(() => {
      this.indicatorTarget.classList.remove("fa-bounce")
      this.indicatorTarget.style.removeProperty("--fa-animation-iteration-count")
    }, 2000)
  }
}
