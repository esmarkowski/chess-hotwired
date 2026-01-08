import { Controller } from "@hotwired/stimulus"

// Hotwire-native board interactions:
// - click origin square -> fetch legal moves from server
// - click destination square -> submit move via hidden form (Turbo)
export default class extends Controller {
  static targets = ["square", "form", "from", "to", "promotion", "promotionOverlay", "promotionChoice"]
  static values = {
    gameShareHash: String
  }

  connect() {
    this.selectedFrom = null
    this.legalTargets = new Set()
    this.canMoveSelected = false

    // Map: destination square -> array of promotion codes (e.g. ["q","r","b","n"]) or [null]
    this.legalMovesByTo = new Map()

    this.pendingMove = null
    this.boundKeydown = this.onKeydown.bind(this)
    document.addEventListener("keydown", this.boundKeydown)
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
    if (this.boundStreamRender) {
      document.removeEventListener("turbo:before-stream-render", this.boundStreamRender)
    }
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
      // Only allow moving if this is the player's piece and their turn
      if (!this.canMoveSelected) {
        console.log("Cannot move opponent's piece")
        this.clearSelection()
        return
      }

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

    const url = `/games/${this.gameShareHashValue}/legal_moves?sq=${encodeURIComponent(sq)}`
    const response = await fetch(url, {
      headers: { Accept: "application/json" },
      credentials: "same-origin"
    })

    if (!response.ok) {
      console.log(`Legal moves request failed: ${response.status}`)
      // not a player, not your turn, etc.
      return
    }

    const json = await response.json()
    
    // Store whether this piece can actually be moved
    this.canMoveSelected = json.can_move !== false
    
    // Log for debugging
    if (json.reason) {
      console.log(`Cannot move: ${json.reason}. Your side: ${json.your_side}, side to move: ${json.side_to_move}`)
    }
    
    // Show legal moves even for opponent pieces, but mark them differently
    if (json.piece_side && json.your_side && json.piece_side !== json.your_side) {
      console.log(`Viewing opponent's piece moves (${json.piece_side})`)
    }
    
    // If no legal moves and the game is in check, shake the piece
    if (json.moves && json.moves.length === 0) {
      const isCheck = document.querySelector('.turn-indicator__check')
      if (isCheck) {
        const squareEl = this.findSquareEl(sq)
        const pieceEl = squareEl?.querySelector('.piece')
        if (pieceEl) {
          pieceEl.classList.add('fa-shake')
          pieceEl.style.setProperty('--fa-animation-iteration-count', '1')
          setTimeout(() => {
            pieceEl.classList.remove('fa-shake')
            pieceEl.style.removeProperty('--fa-animation-iteration-count')
          }, 500)
        }
      }
    }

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

    // Use Turbo to submit the form
    this.formTarget.requestSubmit()
    
    // Clear selection immediately after submitting
    this.clearSelection()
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
