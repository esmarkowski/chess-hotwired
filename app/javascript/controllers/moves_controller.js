import { Controller } from "@hotwired/stimulus"

// Highlights board squares when hovering over moves in the list
export default class extends Controller {
  static targets = ["move"]

  highlightSquares(event) {
    const moveEl = event.currentTarget
    const fromSquare = moveEl.dataset.fromSquare
    const toSquare = moveEl.dataset.toSquare

    if (!fromSquare || !toSquare) return

    if (this.lastHighlightedMove && this.lastHighlightedMove !== moveEl) {
      this.lastHighlightedMove.classList.remove("is-highlighted")
    }
    moveEl.classList.add("is-highlighted")
    this.lastHighlightedMove = moveEl

    // Dispatch custom event to board controller
    document.dispatchEvent(new CustomEvent("moves:highlight", {
      detail: { from: fromSquare, to: toSquare }
    }))
  }

  clearHighlights(event) {
    const moveEl = event?.currentTarget
    if (moveEl && event?.relatedTarget && moveEl.contains(event.relatedTarget)) return

    if (this.lastHighlightedMove) {
      this.lastHighlightedMove.classList.remove("is-highlighted")
      this.lastHighlightedMove = null
    }

    document.dispatchEvent(new CustomEvent("moves:clear-highlight"))
  }
}
