import { Controller } from "@hotwired/stimulus"

// Toggles dark mode for the entire document and manages moon/sun icon visibility
export default class extends Controller {
  static targets = ["lightIcon", "darkIcon"]

  connect() {
    // Initialize dark mode from localStorage
    const savedTheme = localStorage.getItem("theme")
    if (savedTheme === "dark") {
      document.documentElement.classList.add("dark")
    }
    
    // Update icons based on current state
    this.updateIcons()
  }

  toggle() {
    document.documentElement.classList.toggle("dark")
    
    // Persist preference
    const isDark = document.documentElement.classList.contains("dark")
    localStorage.setItem("theme", isDark ? "dark" : "light")
    
    // Update icons
    this.updateIcons()
  }

  updateIcons() {
    const isDark = document.documentElement.classList.contains("dark")
    
    if (this.hasLightIconTarget && this.hasDarkIconTarget) {
      if (isDark) {
        // Dark mode: hide moon, show sun
        this.lightIconTarget.classList.add("hidden")
        this.darkIconTarget.classList.remove("hidden")
      } else {
        // Light mode: show moon, hide sun
        this.lightIconTarget.classList.remove("hidden")
        this.darkIconTarget.classList.add("hidden")
      }
    }
  }
}
