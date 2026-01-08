import { Controller } from "@hotwired/stimulus"

// Hotwire-native board interactions:
// - click origin square -> fetch legal moves from server
// - click destination square -> submit move via hidden form (Turbo)
export default class extends Controller {
  static targets = ["square", "form", "from", "to", "promotion", "promotionOverlay", "promotionChoice"]
  static values = {
    gameId: Number
  }

  connect() {
    this.selectedFrom = null
    this.legalTargets = new Set()

    // Map: destination square -> array of promotion codes (e.g. ["q","r","b","n"]) or [null]
    this.legalMovesByTo = new Map()

    this.pendingMove = null
    this.boundKeydown = this.onKeydown.bind(this)
    document.addEventListener("keydown", this.boundKeydown)
    
    // If this is a reconnection after Turbo replace and we have a last move, animate it
    if (window.lastMoveAnimation) {
      const { to } = window.lastMoveAnimation
      setTimeout(() => {
        const toSquare = this.findSquareEl(to)
        if (toSquare) {
          const piece = toSquare.querySelector(".piece i")
          if (piece && piece.textContent.trim()) {
            piece.style.setProperty("--fa-animation-iteration-count", "1")
            piece.classList.add("fa-bounce")
            setTimeout(() => {
              piece.classList.remove("fa-bounce")
              piece.style.removeProperty("--fa-animation-iteration-count")
            }, 1000)
          }
        }
        window.lastMoveAnimation = null
      }, 50)
    }
  }

  flipBoard() {
    const ranks = this.element.querySelectorAll('.board__rank')
    const parent = ranks[0]?.parentElement
    if (parent) {
      Array.from(ranks).reverse().forEach(rank => parent.appendChild(rank))
    }
  }

  disconnect() {
    document.removeEventListener("keydown", this.boundKeydown)
  }

  async clickSquare(event) {
    if (this.isPromotionPromptOpen()) return

    const sq = event.currentTarget.dataset.square

    if (!this.selectedFrom) {
      await this.selectFrom(sq)
      return
    }

    if (sq === this.selectedFrom) {
      this.clearSelection()
      return
    }

    if (this.legalTargets.has(sq)) {
      const promotions = this.legalMovesByTo.get(sq) || []
      const promotionOptions = Array.from(new Set(promotions.filter(Boolean)))

      if (promotionOptions.length > 0) {
        this.pendingMove = { from: this.selectedFrom, to: sq }
        this.openPromotionPrompt(promotionOptions)
        return
      }

      this.submitMove(this.selectedFrom, sq, "")
      this.clearSelection()
      return
    }

    // switch selection
    await this.selectFrom(sq)
  }

  async selectFrom(sq) {
    this.clearSelection()
    this.selectedFrom = sq
    this.markSquareSelected(sq)

    const url = `/games/${this.gameIdValue}/legal_moves?sq=${encodeURIComponent(sq)}`
    const response = await fetch(url, {
      headers: { Accept: "application/json" },
      credentials: "same-origin"
    })

    if (!response.ok) {
      // not a player, not your turn, etc.
      return
    }

    const json = await response.json()

    // Payload shape:
    // { from: "e7", moves: [ { to: "e8", promotion: "q" }, { to: "e8", promotion: "r" }, ... ] }
    // Interpretation:
    // - Multiple entries with the same `to` mean different move variants.
    // - If those variants differ by `promotion`, we must prompt user and submit chosen promotion.
    const moves = json.moves || []

    const movesByTo = new Map()
    moves.forEach((m) => {
      const to = m.to
      const promotion = m.promotion || null
      if (!movesByTo.has(to)) movesByTo.set(to, [])
      movesByTo.get(to).push(promotion)
    })

    this.legalMovesByTo = movesByTo
    this.legalTargets = new Set(Array.from(movesByTo.keys()))
    this.legalTargets.forEach((t) => this.markSquareLegal(t))
  }

  async submitMove(from, to, promotion = "") {
    // Store the move globally so connect() can animate after Turbo replaces the board
    window.lastMoveAnimation = { from, to }
    
    this.fromTarget.value = from
    this.toTarget.value = to
    this.promotionTarget.value = promotion || ""

    this.formTarget.requestSubmit()
  }

  clearSelection() {
    this.selectedFrom = null
    this.legalTargets = new Set()
    this.legalMovesByTo = new Map()

    this.squareTargets.forEach((el) => {
      el.classList.remove("square--selected")
      el.classList.remove("square--legal")
    })
  }

  openPromotionPrompt(options) {
    if (!this.hasPromotionOverlayTarget) return

    // Reset / hide all choices first
    if (this.hasPromotionChoiceTarget) {
      this.promotionChoiceTargets.forEach((btn) => {
        btn.classList.add("hidden")
      })
    }

    const optionSet = new Set(options.map((o) => o.toLowerCase()))
    this.promotionChoiceTargets.forEach((btn) => {
      const code = (btn.dataset.promotion || "").toLowerCase()
      if (optionSet.has(code)) {
        btn.classList.remove("hidden")
      }
    })

    this.promotionOverlayTarget.classList.remove("hidden")
  }

  cancelPromotion(event) {
    if (event) event.preventDefault()
    this.pendingMove = null
    this.closePromotionPrompt()
  }

  choosePromotion(event) {
    event.preventDefault()

    if (!this.pendingMove) return

    const promotion = (event.currentTarget.dataset.promotion || "").toLowerCase()
    this.submitMove(this.pendingMove.from, this.pendingMove.to, promotion)

    this.pendingMove = null
    this.closePromotionPrompt()
    this.clearSelection()
  }

  stopPropagation(event) {
    event.stopPropagation()
  }

  closePromotionPrompt() {
    if (!this.hasPromotionOverlayTarget) return
    this.promotionOverlayTarget.classList.add("hidden")
  }

  isPromotionPromptOpen() {
    return this.hasPromotionOverlayTarget && !this.promotionOverlayTarget.classList.contains("hidden")
  }

  onKeydown(event) {
    if (event.key !== "Escape") return
    if (!this.isPromotionPromptOpen()) return
    this.cancelPromotion(event)
  }

  markSquareSelected(sq) {
    const el = this.findSquareEl(sq)
    if (el) el.classList.add("square--selected")
  }

  markSquareLegal(sq) {
    const el = this.findSquareEl(sq)
    if (el) el.classList.add("square--legal")
  }

  findSquareEl(sq) {
    return this.squareTargets.find((el) => el.dataset.square === sq)
  }
}
