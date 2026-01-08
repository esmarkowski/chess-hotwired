import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["status", "menu", "moves"]
  static values = {
    gameId: Number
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

    this.menuTarget.classList.toggle("hidden")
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
    await this.copyText(window.location.href)
    this.flash("Link copied")
    this.closeMenu()
  }

  async copyFen() {
    const url = `/games/${this.gameIdValue}/export`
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

    const ranks = board.querySelectorAll('.board__rank')
    const parent = ranks[0]?.parentElement
    if (parent) {
      Array.from(ranks).reverse().forEach(rank => parent.appendChild(rank))
      this.flash("Board flipped")
    }
    this.closeMenu()
  }

  async copyText(text) {
    if (navigator.clipboard && navigator.clipboard.writeText) {
      await navigator.clipboard.writeText(text)
      return
    }

    // Fallback for older browsers
    const textarea = document.createElement("textarea")
    textarea.value = text
    textarea.setAttribute("readonly", "")
    textarea.style.position = "absolute"
    textarea.style.left = "-9999px"
    document.body.appendChild(textarea)
    textarea.select()
    document.execCommand("copy")
    document.body.removeChild(textarea)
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
