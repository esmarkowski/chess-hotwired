import { Controller } from "@hotwired/stimulus"

// Plays audio feedback for chess moves using a sound sprite
// 
// SOUND CONFIGURATION:
// Edit sound timings in: config/sounds.yml
//
// Supported events:
// - chess:move-success     -> plays move sound
// - chess:move-invalid     -> plays invalid sound
// - chess:check-white      -> plays check sound for white player
// - chess:check-black      -> plays check sound for black player
// - chess:checkmate-white  -> plays checkmate sound (white wins)
// - chess:checkmate-black  -> plays checkmate sound (black wins)
// - chess:stalemate        -> plays stalemate sound
export default class extends Controller {
  static values = {
    config: Object
  }

  connect() {
    // Load sound configuration from data attribute (loaded from YAML)
    this.config = this.configValue
    
    console.log('Sound controller connected with config:', this.config)
    
    // Preload single audio sprite file
    this.audio = new Audio(this.config.spriteUrl)
    this.audio.preload = 'auto'
    
    // Log when audio is ready
    this.audio.addEventListener('canplaythrough', () => {
      console.log('Audio sprite loaded and ready:', this.config.spriteUrl)
    })
    
    this.audio.addEventListener('error', (e) => {
      console.error('Audio loading error:', e)
    })
    
    // Bind all event handlers
    this.boundMoveSuccess = this.onMoveSuccess.bind(this)
    this.boundMoveInvalid = this.onMoveInvalid.bind(this)
    this.boundCheckWhite = this.onCheckWhite.bind(this)
    this.boundCheckBlack = this.onCheckBlack.bind(this)
    this.boundCheckmateWhite = this.onCheckmateWhite.bind(this)
    this.boundCheckmateBlack = this.onCheckmateBlack.bind(this)
    this.boundStalemate = this.onStalemate.bind(this)
    this.boundPromotion = this.onPromotion.bind(this)
    this.boundCastle = this.onCastle.bind(this)
    
    // Listen for all chess events
    document.addEventListener('chess:move-success', this.boundMoveSuccess)
    document.addEventListener('chess:move-invalid', this.boundMoveInvalid)
    document.addEventListener('chess:check-white', this.boundCheckWhite)
    document.addEventListener('chess:check-black', this.boundCheckBlack)
    document.addEventListener('chess:checkmate-white', this.boundCheckmateWhite)
    document.addEventListener('chess:checkmate-black', this.boundCheckmateBlack)
    document.addEventListener('chess:stalemate', this.boundStalemate)
    document.addEventListener('chess:promotion', this.boundPromotion)
    document.addEventListener('chess:castle', this.boundCastle)
    
    // Track timeout for stopping sound after duration
    this.stopTimeout = null
  }

  disconnect() {
    // Clean up all event listeners and timers
    document.removeEventListener('chess:move-success', this.boundMoveSuccess)
    document.removeEventListener('chess:move-invalid', this.boundMoveInvalid)
    document.removeEventListener('chess:check-white', this.boundCheckWhite)
    document.removeEventListener('chess:check-black', this.boundCheckBlack)
    document.removeEventListener('chess:checkmate-white', this.boundCheckmateWhite)
    document.removeEventListener('chess:checkmate-black', this.boundCheckmateBlack)
    document.removeEventListener('chess:stalemate', this.boundStalemate)
    document.removeEventListener('chess:promotion', this.boundPromotion)
    document.removeEventListener('chess:castle', this.boundCastle)
    if (this.stopTimeout) {
      clearTimeout(this.stopTimeout)
    }
  }

  // Event handlers
  onMoveSuccess(event) {
    this.playMove()
  }

  onMoveInvalid(event) {
    this.playInvalid()
  }

  onCheckWhite(event) {
    this.playCheckWhite()
  }

  onCheckBlack(event) {
    this.playCheckBlack()
  }

  onCheckmateWhite(event) {
    console.log('Checkmate White event received')
    this.playCheckmateWhite()
  }

  onCheckmateBlack(event) {
    console.log('Checkmate Black event received')
    this.playCheckmateBlack()
  }

  onStalemate(event) {
    this.playStalemate()
  }

  onPromotion(event) {
    this.playPromotion()
  }

  onCastle(event) {
    this.playCastle()
  }

  // Playback methods
  playMove() {
    const sound = this.config.sounds.move
    this.playSprite(sound.start, sound.duration)
  }

  playInvalid() {
    const sound = this.config.sounds.invalid
    this.playSprite(sound.start, sound.duration)
  }

  playCheckWhite() {
    const sound = this.config.sounds.checkWhite
    this.playSprite(sound.start, sound.duration)
  }

  playCheckBlack() {
    const sound = this.config.sounds.checkBlack
    this.playSprite(sound.start, sound.duration)
  }

  playCheckmateWhite() {
    console.log('Playing checkmate white sound:', this.config.sounds.checkmateWhite)
    const sound = this.config.sounds.checkmateWhite
    this.playSprite(sound.start, sound.duration)
  }

  playCheckmateBlack() {
    console.log('Playing checkmate black sound:', this.config.sounds.checkmateBlack)
    const sound = this.config.sounds.checkmateBlack
    this.playSprite(sound.start, sound.duration)
  }

  playStalemate() {
    const sound = this.config.sounds.stalemate
    this.playSprite(sound.start, sound.duration)
  }

  playPromotion() {
    const sound = this.config.sounds.promotion
    this.playSprite(sound.start, sound.duration)
  }

  playCastle() {
    const sound = this.config.sounds.castle
    this.playSprite(sound.start, sound.duration)
  }

  playSprite(startTime, duration) {
    console.log(`Playing sprite: start=${startTime}, duration=${duration}`)
    try {
      // Clear any existing stop timeout
      if (this.stopTimeout) {
        clearTimeout(this.stopTimeout)
      }

      // Set the audio to start at the specified time
      this.audio.currentTime = startTime
      
      // Play the audio
      this.audio.play()
        .then(() => console.log('Audio playing successfully'))
        .catch(err => {
          console.warn('Sound playback failed:', err)
        })
      
      // Stop after the specified duration
      this.stopTimeout = setTimeout(() => {
        this.audio.pause()
        console.log('Audio stopped after duration')
      }, duration * 1000) // Convert to milliseconds
    } catch (e) {
      console.warn('Sound sprite error:', e)
    }
  }
}
