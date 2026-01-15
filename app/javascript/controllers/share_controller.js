import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["status", "menu", "moves"]
  static values = {
    gameHash: String
  }

  connect() {
    this._onDocumentClick = this.onDocumentClick.bind(this)
    this._onDocumentKeydown = this.onDocumentKeydown.bind(this)

    document.addEventListener("click", this._onDocumentClick)
    document.addEventListener("keydown", this._onDocumentKeydown)
  }

  disconnect() {
    document.removeEventListener("click", this._onDocumentClick)
    document.removeEventListener("keydown", this._onDocumentKeydown)
  }

  toggleMenu(event) {
    event.preventDefault()
    event.stopPropagation()
    if (!this.hasMenuTarget) return

    const menu = this.menuTarget
    const button = event.currentTarget
    
    // Check if menu should open above or below
    if (menu.classList.contains("hidden")) {
      const menuHeight = 400 // Approximate menu height
      const buttonRect = button.getBoundingClientRect()
      const spaceBelow = window.innerHeight - buttonRect.bottom
      
      if (spaceBelow < menuHeight) {
        // Open above
        menu.classList.add("bottom-full", "mb-2")
        menu.classList.remove("top-full", "mt-2")
      } else {
        // Open below
        menu.classList.add("top-full")
        menu.classList.remove("bottom-full", "mb-2")
      }
    }
    
    menu.classList.toggle("hidden")
  }
  
  copyInviteLink(event) {
    const shareHash = event.currentTarget.dataset.shareHashValue || this.gameHashValue
    const url = `${window.location.origin}/games/${shareHash}/join`
    
    this.copyText(url)
      .then(() => this.flash("Invite link copied!"))
      .catch(error => {
        console.error("Failed to copy invite link:", error)
        this.flash("Copy failed")
      })
  }

  closeMenu() {
    if (!this.hasMenuTarget) return
    this.menuTarget.classList.add("hidden")
  }

  onDocumentClick(event) {
    if (this.element.contains(event.target)) return
    this.closeMenu()
  }

  onDocumentKeydown(event) {
    if (event.key !== "Escape") return
    this.closeMenu()
  }

  async copyLink() {
    try {
      await this.copyText(window.location.href)
      this.flash("Link copied")
    } catch (error) {
      console.error("Failed to copy link:", error)
      this.flash("Copy failed")
    }
    this.closeMenu()
  }

  async copyFen() {
    try {
      const url = `/games/${this.gameHashValue}/export`
      const response = await fetch(url, {
        headers: { Accept: "application/json" },
        credentials: "same-origin"
      })

      if (!response.ok) {
        this.flash("Could not fetch FEN")
        this.closeMenu()
        return
      }

      const json = await response.json()
      const fen = json.fen

      if (!fen) {
        this.flash("No FEN available")
        this.closeMenu()
        return
      }

      await this.copyText(fen)
      this.flash("FEN copied")
    } catch (error) {
      console.error("Failed to copy FEN:", error)
      this.flash("Copy failed")
    }
    this.closeMenu()
  }

  toggleMoves() {
    if (!this.hasMovesTarget) {
      this.flash("Moves unavailable")
      this.closeMenu()
      return
    }

    this.movesTarget.classList.toggle("hidden")
    this.flash(this.movesTarget.classList.contains("hidden") ? "Moves hidden" : "Moves shown")
    this.closeMenu()
  }

  flipBoard() {
    const board = document.querySelector('[data-controller="board"]')
    if (!board) {
      this.flash("Board not found")
      this.closeMenu()
      return
    }

    // For proper board flipping with correct colors and coordinates,
    // use the board controller's flip method
    const boardController = this.application.getControllerForElementAndIdentifier(board, 'board')
    if (boardController && boardController.flipBoard) {
      boardController.flipBoard()
      this.flash("Board flipped")
    }
    this.closeMenu()
  }

  toggleCoordinates() {
    const board = document.querySelector('[data-controller="board"]')
    if (!board) {
      this.flash("Board not found")
      this.closeMenu()
      return
    }

    board.classList.toggle('board--show-coordinates')
    const isShown = board.classList.contains('board--show-coordinates')
    this.flash(isShown ? "Coordinates shown" : "Coordinates hidden")
    this.closeMenu()
  }

  async copyText(text) {
    try {
      if (navigator.clipboard && navigator.clipboard.writeText) {
        await navigator.clipboard.writeText(text)
        return
      }
    } catch (error) {
      console.warn("Clipboard API failed, using fallback:", error)
    }

    // Fallback for older browsers or when clipboard API fails
    try {
      const textarea = document.createElement("textarea")
      textarea.value = text
      textarea.setAttribute("readonly", "")
      textarea.style.position = "fixed"  // Use fixed instead of absolute
      textarea.style.top = "0"
      textarea.style.left = "0"
      textarea.style.width = "2em"
      textarea.style.height = "2em"
      textarea.style.padding = "0"
      textarea.style.border = "none"
      textarea.style.outline = "none"
      textarea.style.boxShadow = "none"
      textarea.style.background = "transparent"
      textarea.style.opacity = "0"
      document.body.appendChild(textarea)
      textarea.focus()
      textarea.select()
      textarea.setSelectionRange(0, text.length)  // For mobile devices
      const success = document.execCommand("copy")
      document.body.removeChild(textarea)
      if (!success) {
        throw new Error("execCommand('copy') failed")
      }
    } catch (fallbackError) {
      console.error("All copy methods failed:", fallbackError)
      throw fallbackError
    }
  }

  flash(message) {
    if (!this.hasStatusTarget) return

    this.statusTarget.textContent = message
    clearTimeout(this._flashTimer)
    this._flashTimer = setTimeout(() => {
      this.statusTarget.textContent = ""
    }, 1200)
  }
}
