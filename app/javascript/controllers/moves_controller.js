import { Controller } from "@hotwired/stimulus"

// Highlights board squares when hovering over moves in the list
export default class extends Controller {
  static targets = ["move"]
  
  highlightSquares(event) {
    const moveEl = event.currentTarget
    const fromSquare = moveEl.dataset.fromSquare
    const toSquare = moveEl.dataset.toSquare
    
    if (!fromSquare || !toSquare) return
    
    // Dispatch custom event to board controller
    document.dispatchEvent(new CustomEvent('moves:highlight', {
      detail: { from: fromSquare, to: toSquare }
    }))
  }
  
  clearHighlights(event) {
    document.dispatchEvent(new CustomEvent('moves:clear-highlight'))
  }
}
