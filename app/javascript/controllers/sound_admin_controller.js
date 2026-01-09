import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["soundCard", "startTime", "duration", "status", "name", "saveButton"]
  static values = {
    spriteUrl: String
  }

  connect() {
    // Preload audio sprite
    this.audio = new Audio(this.spriteUrlValue)
    this.audio.preload = 'auto'
    this.stopTimeout = null
    this.hoverTimeout = null
  }

  disconnect() {
    if (this.stopTimeout) {
      clearTimeout(this.stopTimeout)
    }
    if (this.hoverTimeout) {
      clearTimeout(this.hoverTimeout)
    }
  }

  startHoverPlay(event) {
    // Slight delay to avoid playing on quick mouseovers
    const card = event.currentTarget
    const soundId = card.dataset.soundId
    
    this.hoverTimeout = setTimeout(() => {
      const startInput = this.startTimeTargets.find(el => el.dataset.soundId === soundId)
      const durationInput = this.durationTargets.find(el => el.dataset.soundId === soundId)
      
      const start = parseFloat(startInput.value)
      const duration = parseFloat(durationInput.value)
      
      this.playSpriteSegment(start, duration, soundId)
    }, 300) // 300ms delay
  }

  stopHoverPlay(event) {
    // Clear hover timeout if mouse leaves before play starts
    if (this.hoverTimeout) {
      clearTimeout(this.hoverTimeout)
      this.hoverTimeout = null
    }
    
    // Stop playing audio if currently playing
    if (!this.audio.paused) {
      this.audio.pause()
      if (this.stopTimeout) {
        clearTimeout(this.stopTimeout)
        this.stopTimeout = null
      }
      
      const card = event.currentTarget
      const soundId = card.dataset.soundId
      this.updateStatus(soundId, 'Ready', 'text-slate-500')
    }
  }

  playSound(event) {
    const soundName = event.currentTarget.dataset.soundName
    const soundId = event.currentTarget.closest('[data-sound-id]').dataset.soundId
    
    // Find the corresponding inputs
    const startInput = this.startTimeTargets.find(el => el.dataset.soundId === soundId)
    const durationInput = this.durationTargets.find(el => el.dataset.soundId === soundId)
    
    const start = parseFloat(startInput.value)
    const duration = parseFloat(durationInput.value)
    
    this.playSpriteSegment(start, duration, soundId)
  }

  playSpriteSegment(start, duration, soundId) {
    try {
      // Clear any existing timeout
      if (this.stopTimeout) {
        clearTimeout(this.stopTimeout)
      }

      // Set audio to start position
      this.audio.currentTime = start
      
      // Play
      this.audio.play().catch(err => {
        console.warn('Playback failed:', err)
        this.updateStatus(soundId, '❌ Playback failed', 'text-red-600')
      })
      
      this.updateStatus(soundId, '🔊 Playing...', 'text-green-600')
      
      // Stop after duration
      this.stopTimeout = setTimeout(() => {
        this.audio.pause()
        this.updateStatus(soundId, '✓ Ready', 'text-slate-500')
      }, duration * 1000)
    } catch (e) {
      console.error('Sound playback error:', e)
      this.updateStatus(soundId, '❌ Error', 'text-red-600')
    }
  }

  async updateSound(event) {
    const soundId = event.target.dataset.soundId
    const startInput = this.startTimeTargets.find(el => el.dataset.soundId === soundId)
    const durationInput = this.durationTargets.find(el => el.dataset.soundId === soundId)
    const nameInput = this.nameTargets.find(el => el.dataset.soundId === soundId)
    
    const startTime = parseFloat(startInput.value)
    const duration = parseFloat(durationInput.value)
    const name = nameInput.value.trim()
    
    this.updateStatus(soundId, '💾 Saving...', 'text-blue-600')
    
    try {
      const response = await fetch(`/sounds/${soundId}`, {
        method: 'PATCH',
        headers: {
          'Content-Type': 'application/json',
          'X-CSRF-Token': document.querySelector('[name="csrf-token"]').content
        },
        body: JSON.stringify({
          sound_event: {
            name: name,
            start_time: startTime,
            duration: duration
          }
        })
      })
      
      const data = await response.json()
      
      if (data.success) {
        this.updateStatus(soundId, '✓ Saved', 'text-green-600')
        setTimeout(() => {
          this.updateStatus(soundId, 'Ready', 'text-slate-500')
        }, 2000)
      } else {
        // Restore original value if save failed
        if (data.errors.some(err => err.includes('Name'))) {
          // Will be restored by the server's validation, but we could add UI feedback here
        }
        this.updateStatus(soundId, '❌ Error: ' + data.errors.join(', '), 'text-red-600')
      }
    } catch (error) {
      console.error('Update failed:', error)
      this.updateStatus(soundId, '❌ Network error', 'text-red-600')
    }
  }

  async resetSound(event) {
    const soundId = event.currentTarget.dataset.soundId
    
    if (!confirm('Reset this sound to its default value?')) {
      return
    }
    
    this.updateStatus(soundId, '🔄 Resetting...', 'text-blue-600')
    
    try {
      const response = await fetch(`/sounds/${soundId}/reset`, {
        method: 'POST',
        headers: {
          'X-CSRF-Token': document.querySelector('[name="csrf-token"]').content
        }
      })
      
      const data = await response.json()
      
      if (data.success) {
        // Update the inputs with new values
        const startInput = this.startTimeTargets.find(el => el.dataset.soundId === soundId)
        const durationInput = this.durationTargets.find(el => el.dataset.soundId === soundId)
        
        startInput.value = data.sound.start
        durationInput.value = data.sound.duration
        
        this.updateStatus(soundId, '✓ Reset complete', 'text-green-600')
        setTimeout(() => {
          this.updateStatus(soundId, 'Ready', 'text-slate-500')
        }, 2000)
      } else {
        this.updateStatus(soundId, '❌ Error: ' + data.errors.join(', '), 'text-red-600')
      }
    } catch (error) {
      console.error('Reset failed:', error)
      this.updateStatus(soundId, '❌ Network error', 'text-red-600')
    }
  }

  updateStatus(soundId, message, colorClass) {
    const statusEl = this.statusTargets.find(el => el.dataset.soundId === soundId)
    if (statusEl) {
      statusEl.textContent = message
      statusEl.className = `mt-2 text-xs ${colorClass}`
    }
  }
}
