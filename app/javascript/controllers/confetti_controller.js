import { Controller } from "@hotwired/stimulus"

// Confetti controller for celebrating checkmate with chess piece confetti
export default class extends Controller {
  connect() {
    this.createConfetti()
  }

  createConfetti() {
    const pieces = ['♔', '♕', '♖', '♗', '♘', '♙', '♚', '♛', '♜', '♝', '♞', '♟']
    
    // Use theme colors instead of hardcoded
    const colors = [
      getComputedStyle(document.documentElement).getPropertyValue('--color-text-primary').trim(),
      getComputedStyle(document.documentElement).getPropertyValue('--color-primary').trim(),
      getComputedStyle(document.documentElement).getPropertyValue('--color-text-success').trim(),
      getComputedStyle(document.documentElement).getPropertyValue('--color-text-warning').trim()
    ].filter(c => c) // Remove empty values
    
    // Fallback if theme colors not loaded
    const fallbackColors = ['#000000', '#ed4264', '#10b981', '#f59e0b']
    const finalColors = colors.length > 0 ? colors : fallbackColors
    
    const confettiCount = 50

    for (let i = 0; i < confettiCount; i++) {
      setTimeout(() => {
        const confetti = document.createElement('div')
        confetti.textContent = pieces[Math.floor(Math.random() * pieces.length)]
        confetti.className = 'confetti'
        confetti.style.left = Math.random() * 100 + '%'
        confetti.style.color = finalColors[Math.floor(Math.random() * finalColors.length)]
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
