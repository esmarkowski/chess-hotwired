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
    
    // Listen for Turbo Stream renders to detect game status changes
    this.boundStreamRender = this.onTurboStreamRender.bind(this)
    document.addEventListener("turbo:before-stream-render", this.boundStreamRender)
    
    // Listen for move hover highlights
    this.boundMoveHighlight = this.onMoveHighlight.bind(this)
    this.boundClearHighlight = this.onClearHighlight.bind(this)
    document.addEventListener("moves:highlight", this.boundMoveHighlight)
    document.addEventListener("moves:clear-highlight", this.boundClearHighlight)
    
    // Track last known game status to avoid duplicate sound events
    this.lastGameStatus = null
    
    // Check game status on initial page load
    setTimeout(() => {
      this.checkGameStatus()
    }, 100)
  }

  flipBoard() {
    const board = this.element
    const currentSide = board.dataset.viewerSide || 'white'
    const newSide = currentSide === 'white' ? 'black' : 'white'
    
    // Update data attribute
    board.dataset.viewerSide = newSide
    
    const ranks = board.querySelectorAll('.board__rank')
    const parent = ranks[0]?.parentElement
    
    if (parent) {
      // Reverse rank order (1-8 becomes 8-1 or vice versa)
      Array.from(ranks).reverse().forEach(rank => parent.appendChild(rank))
      
      // Reverse squares within each rank (a-h becomes h-a or vice versa)
      ranks.forEach(rank => {
        const squares = Array.from(rank.querySelectorAll('.square'))
        squares.reverse().forEach(square => rank.appendChild(square))
      })
    }
    
    // Update edge classes for coordinates
    const squares = board.querySelectorAll('.square')
    squares.forEach(square => {
      const file = square.dataset.file
      const rank = square.dataset.rank
      
      // Remove old edge classes
      square.classList.remove('square--left-edge', 'square--bottom-edge')
      
      // Add new edge classes based on flipped perspective
      const isLeftEdge = newSide === 'black' ? file === 'h' : file === 'a'
      const isBottomEdge = newSide === 'black' ? rank === '8' : rank === '1'
      
      if (isLeftEdge) {
        square.classList.add('square--left-edge')
      }
      if (isBottomEdge) {
        square.classList.add('square--bottom-edge')
      }
    })
  }

  disconnect() {
    document.removeEventListener("keydown", this.boundKeydown)
    if (this.boundStreamRender) {
      document.removeEventListener("turbo:before-stream-render", this.boundStreamRender)
    }
    if (this.boundMoveHighlight) {
      document.removeEventListener("moves:highlight", this.boundMoveHighlight)
    }
    if (this.boundClearHighlight) {
      document.removeEventListener("moves:clear-highlight", this.boundClearHighlight)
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
        
        // Shake the piece
        const squareEl = this.findSquareEl(this.selectedFrom)
        const pieceEl = squareEl ? squareEl.querySelector('.piece') : null
        if (pieceEl) {
          pieceEl.classList.add('fa-shake')
          pieceEl.style.setProperty('--fa-animation-iteration-count', '1')
          setTimeout(() => {
            pieceEl.classList.remove('fa-shake')
            pieceEl.style.removeProperty('--fa-animation-iteration-count')
          }, 500)
        }
        
        document.dispatchEvent(new CustomEvent('chess:move-invalid', { 
          detail: { reason: 'not_your_piece', square: sq } 
        }))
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
    
    // Dispatch invalid move event if player cannot move this piece
    if (json.can_move === false && json.reason) {
      // Shake the piece
      const squareEl = this.findSquareEl(sq)
      const pieceEl = squareEl ? squareEl.querySelector('.piece') : null
      if (pieceEl) {
        pieceEl.classList.add('fa-shake')
        pieceEl.style.setProperty('--fa-animation-iteration-count', '1')
        setTimeout(() => {
          pieceEl.classList.remove('fa-shake')
          pieceEl.style.removeProperty('--fa-animation-iteration-count')
        }, 500)
      }
      
      document.dispatchEvent(new CustomEvent('chess:move-invalid', { 
        detail: { reason: json.reason, square: sq } 
      }))
    }
    
    // Show legal moves even for opponent pieces, but mark them differently
    if (json.piece_side && json.your_side && json.piece_side !== json.your_side) {
      console.log(`Viewing opponent's piece moves (${json.piece_side})`)
    }
    
    // If no legal moves, shake the piece
    if (json.moves && json.moves.length === 0) {
      const squareEl = this.findSquareEl(sq)
      const pieceEl = squareEl ? squareEl.querySelector('.piece') : null
      if (pieceEl) {
        pieceEl.classList.add('fa-shake')
        pieceEl.style.setProperty('--fa-animation-iteration-count', '1')
        setTimeout(() => {
          pieceEl.classList.remove('fa-shake')
          pieceEl.style.removeProperty('--fa-animation-iteration-count')
        }, 500)
      }
      // Dispatch invalid move event for no legal moves
      document.dispatchEvent(new CustomEvent('chess:move-invalid', { 
        detail: { reason: 'no_legal_moves', square: sq } 
      }))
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
    
    // Dispatch appropriate sound event
    if (promotion) {
      // Promotion move - play promotion sound instead of regular move
      document.dispatchEvent(new CustomEvent('chess:promotion', { 
        detail: { from, to, promotion } 
      }))
    } else {
      // Check if this is a castling move (king moves 2 squares horizontally)
      const fromFile = from.charCodeAt(0)
      const toFile = to.charCodeAt(0)
      const fromRank = from[1]
      const toRank = to[1]
      const isCastling = fromRank === toRank && Math.abs(fromFile - toFile) === 2
      
      if (isCastling) {
        document.dispatchEvent(new CustomEvent('chess:castle', { 
          detail: { from, to } 
        }))
      } else {
        // Regular move
        document.dispatchEvent(new CustomEvent('chess:move-success', { 
          detail: { from, to } 
        }))
      }
    }
    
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

  onTurboStreamRender(event) {
    // After Turbo updates the DOM, check for game status changes
    setTimeout(() => {
      this.checkGameStatus()
    }, 100)
  }

  checkGameStatus() {
    console.log('Checking game status...')
    
    // Look for status indicators in the DOM
    const checkIndicator = document.querySelector('.turn-indicator__check')
    const gameOverIndicators = document.querySelectorAll('.turn-indicator__game-over')
    const turnIndicator = document.querySelector('.turn-indicator__player')
    
    console.log('Found check indicator:', checkIndicator)
    const gameOverTexts = Array.from(gameOverIndicators).map(el => el.textContent)
    console.log('Found game over indicators:', gameOverIndicators.length, gameOverTexts)
    console.log('Found turn indicator:', turnIndicator ? turnIndicator.textContent : null)
    
    // Determine current game status
    let currentStatus = null
    
    if (gameOverIndicators.length > 0) {
      // Check for checkmate or stalemate
      gameOverIndicators.forEach(indicator => {
        const text = indicator.textContent.trim()
        console.log('Game over indicator text:', text)
        if (text.includes('Checkmate')) {
          // Determine winner by checking who's NOT to move (game is over)
          // The winner is opposite of whoever would move next
          const indicatorEl = document.querySelector('[data-turn-indicator-target="indicator"]')
          const turnText = indicatorEl ? indicatorEl.textContent : ''
          const wasWhiteTurn = turnText.toLowerCase().includes('white')
          currentStatus = wasWhiteTurn ? 'checkmate-black' : 'checkmate-white'
          console.log('Detected checkmate, status:', currentStatus)
        } else if (text.includes('Stalemate')) {
          currentStatus = 'stalemate'
          console.log('Detected stalemate')
        }
      })
    } else if (checkIndicator) {
      // A player is in check - determine which one
      const turnText = turnIndicator ? turnIndicator.textContent : ''
      const isWhiteTurn = turnText.toLowerCase().includes('white')
      currentStatus = isWhiteTurn ? 'check-white' : 'check-black'
      console.log('Detected check, status:', currentStatus)
    }
    
    // Only dispatch event if status changed (avoid duplicates)
    if (currentStatus && currentStatus !== this.lastGameStatus) {
      console.log(`Game status changed: ${this.lastGameStatus} -> ${currentStatus}`)
      console.log('Dispatching event:', `chess:${currentStatus}`)
      document.dispatchEvent(new CustomEvent(`chess:${currentStatus}`))
      this.lastGameStatus = currentStatus
    } else {
      console.log('No status change or no status detected')
    }
  }
  
  // Handle move hover highlights from moves list
  onMoveHighlight(event) {
    const { from, to } = event.detail
    const fromSquare = this.findSquareEl(from)
    const toSquare = this.findSquareEl(to)
    
    if (fromSquare) {
      fromSquare.classList.add("square--highlight-from")
    }
    if (toSquare) {
      toSquare.classList.add("square--highlight-to")
    }
  }
  
  onClearHighlight(event) {
    this.squareTargets.forEach(el => {
      el.classList.remove("square--highlight-from")
      el.classList.remove("square--highlight-to")
    })
  }
}
