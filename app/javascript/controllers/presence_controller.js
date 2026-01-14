import { Controller } from "@hotwired/stimulus"
import { createConsumer } from "@rails/actioncable"

export default class extends Controller {
  static targets = ["indicator"]
  static values = {
    gameId: Number,
    userId: Number
  }

  connect() {
    console.log("Presence controller connected", this.gameIdValue, this.userIdValue)
    this.reconnectAttempts = 0
    this.maxReconnectAttempts = 5
    this.consumer = createConsumer()
    this.subscription = this.consumer.subscriptions.create(
      {
        channel: "PresenceChannel",
        game_id: this.gameIdValue
      },
      {
        connected: this.connected.bind(this),
        disconnected: this.disconnected.bind(this),
        rejected: this.rejected.bind(this),
        received: this.received.bind(this)
      }
    )
  }

  disconnect() {
    console.log("Presence controller disconnecting")
    if (this.subscription) {
      this.subscription.unsubscribe()
    }
    if (this.consumer) {
      this.consumer.disconnect()
    }
    if (this.reconnectTimeout) {
      clearTimeout(this.reconnectTimeout)
    }
  }

  connected() {
    // When we connect, send our presence
    console.log("ActionCable connected, sending appear")
    this.reconnectAttempts = 0
    this.subscription.perform("appear", { user_id: this.userIdValue })
    
    // Set up heartbeat to maintain presence
    this.startHeartbeat()
  }

  disconnected() {
    // Clean up on disconnect
    console.log("ActionCable disconnected")
    this.stopHeartbeat()
    
    // Attempt to reconnect with exponential backoff
    if (this.reconnectAttempts < this.maxReconnectAttempts) {
      const delay = Math.min(1000 * Math.pow(2, this.reconnectAttempts), 30000)
      console.log(`Reconnecting in ${delay}ms (attempt ${this.reconnectAttempts + 1})`)
      
      this.reconnectTimeout = setTimeout(() => {
        this.reconnectAttempts++
        if (this.consumer) {
          this.consumer.connection.reopen()
        }
      }, delay)
    }
  }
  
  rejected() {
    console.error("Presence subscription rejected")
  }
  
  startHeartbeat() {
    // Send presence every 30 seconds to keep connection alive
    this.heartbeatInterval = setInterval(() => {
      if (this.subscription) {
        this.subscription.perform("appear", { user_id: this.userIdValue })
      }
    }, 30000)
  }
  
  stopHeartbeat() {
    if (this.heartbeatInterval) {
      clearInterval(this.heartbeatInterval)
      this.heartbeatInterval = null
    }
  }

  received(data) {
    // data will contain: { online_count: 2, user_ids: [1, 2] }
    console.log("Presence data received:", data)
    const opponentOnline = data.user_ids && data.user_ids.length > 1
    
    if (this.hasIndicatorTarget) {
      console.log("Updating indicator, opponent online:", opponentOnline)
      if (opponentOnline) {
        this.indicatorTarget.classList.remove("text-slate-400", "text-red-500", "fa-fade")
        this.indicatorTarget.classList.add("text-green-500")
      } else {
        this.indicatorTarget.classList.remove("text-green-500")
        this.indicatorTarget.classList.add("text-slate-400", "fa-fade")
      }
    } else {
      console.log("No indicator target found")
    }
  }
}
