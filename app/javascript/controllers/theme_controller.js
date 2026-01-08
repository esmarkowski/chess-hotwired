import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  connect() {
    // Load saved theme preference or check system preference
    const savedTheme = localStorage.getItem('theme')
    const systemPrefersDark = window.matchMedia('(prefers-color-scheme: dark)').matches
    
    if (savedTheme === 'dark' || (!savedTheme && systemPrefersDark)) {
      document.documentElement.classList.add('dark')
    }
  }
  
  toggleDarkMode() {
    const isDark = document.documentElement.classList.toggle('dark')
    localStorage.setItem('theme', isDark ? 'dark' : 'light')
    
    // Update button icon if needed
    this.updateIcon(isDark)
    
    // Flash notification
    const message = `${isDark ? 'Dark' : 'Light'} mode enabled`
    if (window.Turbo) {
      // If using Turbo, dispatch a custom event
      const event = new CustomEvent('flash', { 
        detail: { message: message }
      })
      window.dispatchEvent(event)
    }
  }
  
  updateIcon(isDark) {
    // Find the dark mode button and update its icon
    const button = this.element.querySelector('[data-action*="theme#toggleDarkMode"]')
    if (button) {
      const icon = button.querySelector('i')
      if (icon) {
        if (isDark) {
          icon.classList.remove('fa-moon')
          icon.classList.add('fa-sun')
        } else {
          icon.classList.remove('fa-sun')
          icon.classList.add('fa-moon')
        }
      }
    }
  }
}
