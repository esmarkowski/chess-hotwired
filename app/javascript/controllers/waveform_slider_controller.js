import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["canvas", "leftHandle", "rightHandle", "startTime", "duration"]
  static values = {
    audioUrl: String,
    soundId: String
  }

  connect() {
    this.audioContext = new (window.AudioContext || window.webkitAudioContext)()
    this.isDraggingLeft = false
    this.isDraggingRight = false
    this.waveformData = null
    this.audioDuration = 0
    
    this.loadAudio()
    this.setupEventListeners()
  }

  disconnect() {
    if (this.audioContext) {
      this.audioContext.close()
    }
  }

  async loadAudio() {
    try {
      const response = await fetch(this.audioUrlValue)
      const arrayBuffer = await response.arrayBuffer()
      const audioBuffer = await this.audioContext.decodeAudioData(arrayBuffer)
      
      this.audioDuration = audioBuffer.duration
      this.waveformData = this.extractWaveformData(audioBuffer)
      this.drawWaveform()
      this.updateHandlePositions()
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
    const startTime = parseFloat(this.startTimeTarget.value)
    const duration = parseFloat(this.durationTarget.value)
    const endTime = startTime + duration
    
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
    
    // Draw selection borders
    ctx.strokeStyle = '#3b82f6'
    ctx.lineWidth = 2
    ctx.beginPath()
    ctx.moveTo(startX, 0)
    ctx.lineTo(startX, height)
    ctx.moveTo(endX, 0)
    ctx.lineTo(endX, height)
    ctx.stroke()
  }

  setupEventListeners() {
    this.leftHandleTarget.addEventListener('mousedown', (e) => {
      e.preventDefault()
      this.isDraggingLeft = true
    })

    this.rightHandleTarget.addEventListener('mousedown', (e) => {
      e.preventDefault()
      this.isDraggingRight = true
    })

    document.addEventListener('mousemove', (e) => {
      if (this.isDraggingLeft || this.isDraggingRight) {
        this.handleDrag(e)
      }
    })

    document.addEventListener('mouseup', () => {
      if (this.isDraggingLeft || this.isDraggingRight) {
        this.isDraggingLeft = false
        this.isDraggingRight = false
        this.triggerUpdate()
      }
    })

    // Redraw when input values change externally
    this.startTimeTarget.addEventListener('change', () => {
      this.updateHandlePositions()
      this.drawWaveform()
    })

    this.durationTarget.addEventListener('change', () => {
      this.updateHandlePositions()
      this.drawWaveform()
    })
  }

  handleDrag(event) {
    const canvas = this.canvasTarget
    const rect = canvas.getBoundingClientRect()
    const x = event.clientX - rect.left
    const percentage = Math.max(0, Math.min(1, x / rect.width))
    const time = percentage * this.audioDuration
    
    if (this.isDraggingLeft) {
      const currentEnd = parseFloat(this.startTimeTarget.value) + parseFloat(this.durationTarget.value)
      const newStart = Math.max(0, Math.min(time, currentEnd - 0.1))
      this.startTimeTarget.value = newStart.toFixed(3)
      this.durationTarget.value = (currentEnd - newStart).toFixed(3)
    } else if (this.isDraggingRight) {
      const currentStart = parseFloat(this.startTimeTarget.value)
      const newEnd = Math.max(currentStart + 0.1, Math.min(time, this.audioDuration))
      this.durationTarget.value = (newEnd - currentStart).toFixed(3)
    }
    
    this.updateHandlePositions()
    this.drawWaveform()
  }

  updateHandlePositions() {
    if (!this.audioDuration) return
    
    const canvas = this.canvasTarget
    const width = canvas.getBoundingClientRect().width
    const startTime = parseFloat(this.startTimeTarget.value)
    const duration = parseFloat(this.durationTarget.value)
    const endTime = startTime + duration
    
    const startX = (startTime / this.audioDuration) * width
    const endX = (endTime / this.audioDuration) * width
    
    this.leftHandleTarget.style.left = `${startX}px`
    this.rightHandleTarget.style.left = `${endX}px`
  }

  triggerUpdate() {
    // Trigger the sound-admin controller's update
    this.startTimeTarget.dispatchEvent(new Event('change', { bubbles: true }))
  }
}
