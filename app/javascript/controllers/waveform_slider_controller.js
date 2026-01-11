import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["canvas", "startSlider", "endSlider", "startTime", "duration", "track"]
  static values = {
    audioUrl: String,
    soundId: String
  }

  connect() {
    this.audioContext = null
    this.waveformData = null
    this.audioDuration = 0
    
    this.loadAudio()
    this.setupEventListeners()
    this.updateTrack()
  }

  disconnect() {
    if (this.audioContext) {
      this.audioContext.close()
    }
  }

  async loadAudio() {
    try {
      this.audioContext = new (window.AudioContext || window.webkitAudioContext)()
      const response = await fetch(this.audioUrlValue)
      const arrayBuffer = await response.arrayBuffer()
      const audioBuffer = await this.audioContext.decodeAudioData(arrayBuffer)
      
      this.audioDuration = audioBuffer.duration
      this.waveformData = this.extractWaveformData(audioBuffer)
      
      // Initialize sliders with correct max
      this.startSliderTarget.max = this.audioDuration
      this.endSliderTarget.max = this.audioDuration
      
      // Set initial values from inputs
      this.startSliderTarget.value = this.startTimeTarget.value
      this.endSliderTarget.value = parseFloat(this.startTimeTarget.value) + parseFloat(this.durationTarget.value)
      
      this.drawWaveform()
      this.updateTrack()
    } catch (error) {
      console.error('Failed to load audio:', error)
    }
  }

  extractWaveformData(audioBuffer) {
    const rawData = audioBuffer.getChannelData(0)
    const samples = 500
    const blockSize = Math.floor(rawData.length / samples)
    const filteredData = []
    
    for (let i = 0; i < samples; i++) {
      let blockStart = blockSize * i
      let sum = 0
      for (let j = 0; j < blockSize; j++) {
        sum += Math.abs(rawData[blockStart + j])
      }
      filteredData.push(sum / blockSize)
    }
    
    return filteredData
  }

  drawWaveform() {
    if (!this.waveformData) return
    
    const canvas = this.canvasTarget
    const ctx = canvas.getContext('2d')
    const width = canvas.width
    const height = canvas.height
    const barWidth = width / this.waveformData.length
    
    // Clear canvas
    ctx.fillStyle = '#1e293b'
    ctx.fillRect(0, 0, width, height)
    
    // Get current selection range
    const startTime = parseFloat(this.startSliderTarget.value)
    const endTime = parseFloat(this.endSliderTarget.value)
    
    const startX = (startTime / this.audioDuration) * width
    const endX = (endTime / this.audioDuration) * width
    
    // Draw waveform bars
    this.waveformData.forEach((value, index) => {
      const x = index * barWidth
      const barHeight = value * height * 0.9
      const y = (height - barHeight) / 2
      
      // Determine if this bar is in the selected range
      const isSelected = x >= startX && x <= endX
      ctx.fillStyle = isSelected ? '#3b82f6' : '#64748b'
      ctx.fillRect(x, y, Math.max(1, barWidth - 1), barHeight)
    })
    
    // Draw selection overlay
    ctx.fillStyle = 'rgba(59, 130, 246, 0.2)'
    ctx.fillRect(startX, 0, endX - startX, height)
  }

  setupEventListeners() {
    // Slider changes
    this.startSliderTarget.addEventListener('input', () => this.handleStartSliderChange())
    this.endSliderTarget.addEventListener('input', () => this.handleEndSliderChange())
    
    // Input field changes
    this.startTimeTarget.addEventListener('change', () => this.syncSlidersFromInputs())
    this.durationTarget.addEventListener('change', () => this.syncSlidersFromInputs())
  }

  handleStartSliderChange() {
    const startVal = parseFloat(this.startSliderTarget.value)
    const endVal = parseFloat(this.endSliderTarget.value)
    
    // Ensure start doesn't exceed end
    if (startVal >= endVal - 0.1) {
      this.startSliderTarget.value = endVal - 0.1
    }
    
    this.updateInputsFromSliders()
    this.updateTrack()
    this.drawWaveform()
  }

  handleEndSliderChange() {
    const startVal = parseFloat(this.startSliderTarget.value)
    const endVal = parseFloat(this.endSliderTarget.value)
    
    // Ensure end doesn't go below start
    if (endVal <= startVal + 0.1) {
      this.endSliderTarget.value = startVal + 0.1
    }
    
    this.updateInputsFromSliders()
    this.updateTrack()
    this.drawWaveform()
  }

  updateInputsFromSliders() {
    const startVal = parseFloat(this.startSliderTarget.value)
    const endVal = parseFloat(this.endSliderTarget.value)
    
    this.startTimeTarget.value = startVal.toFixed(3)
    this.durationTarget.value = (endVal - startVal).toFixed(3)
    
    // Trigger the sound-admin controller's update
    this.startTimeTarget.dispatchEvent(new Event('change', { bubbles: true }))
  }

  syncSlidersFromInputs() {
    const startTime = parseFloat(this.startTimeTarget.value)
    const duration = parseFloat(this.durationTarget.value)
    
    this.startSliderTarget.value = startTime
    this.endSliderTarget.value = startTime + duration
    
    this.updateTrack()
    this.drawWaveform()
  }

  updateTrack() {
    if (!this.audioDuration) return
    
    const startVal = parseFloat(this.startSliderTarget.value)
    const endVal = parseFloat(this.endSliderTarget.value)
    
    const startPercent = (startVal / this.audioDuration) * 100
    const endPercent = (endVal / this.audioDuration) * 100
    
    this.trackTarget.style.left = `${startPercent}%`
    this.trackTarget.style.width = `${endPercent - startPercent}%`
  }
}
