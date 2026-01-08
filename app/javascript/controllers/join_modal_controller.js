import { Controller } from "@hotwired/stimulus"

// Modal controller for join game prompt
export default class extends Controller {
  connect() {
    // Prevent body scroll when modal is open
    document.body.style.overflow = 'hidden'
  }

  disconnect() {
    // Restore body scroll
    document.body.style.overflow = ''
  }

  close(event) {
    if (event) {
      event.preventDefault()
    }
    
    // Remove the modal by hiding it
    this.element.style.display = 'none'
    document.body.style.overflow = ''
  }

  clickOutside(event) {
    // Close modal when clicking the backdrop (outside the modal content)
    if (event.target === this.element) {
      this.close(event)
    }
  }

  stopPropagation(event) {
    // Prevent clicks inside the modal from closing it
    event.stopPropagation()
  }
}
