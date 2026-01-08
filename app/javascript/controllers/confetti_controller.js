import { Controller } from "@hotwired/stimulus"

// Confetti controller for celebrating checkmate with chess piece confetti
export default class extends Controller {
  connect() {
    this.createConfetti()
  }

  createConfetti() {
    const pieces = ['♔', '♕', '♖', '♗', '♘', '♙', '♚', '♛', '♜', '♝', '♞', '♟']
    const colors = ['#ffffff', '#000000', '#f59e0b', '#ef4444', '#10b981']
    const confettiCount = 50

    for (let i = 0; i < confettiCount; i++) {
      setTimeout(() => {
        const confetti = document.createElement('div')
        confetti.textContent = pieces[Math.floor(Math.random() * pieces.length)]
        confetti.className = 'confetti'
        confetti.style.left = Math.random() * 100 + '%'
        confetti.style.color = colors[Math.floor(Math.random() * colors.length)]
        confetti.style.animationDuration = (Math.random() * 2 + 2) + 's'
        confetti.style.animationDelay = '0s'
        confetti.style.fontSize = (Math.random() * 20 + 20) + 'px'
        
        this.element.appendChild(confetti)
        
        // Remove confetti after animation
        setTimeout(() => confetti.remove(), 4000)
      }, i * 50)
    }
  }
}
