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
    this.consumer = createConsumer()
    this.subscription = this.consumer.subscriptions.create(
      {
        channel: "PresenceChannel",
        game_id: this.gameIdValue
      },
      {
        connected: this.connected.bind(this),
        disconnected: this.disconnected.bind(this),
        received: this.received.bind(this)
      }
    )
  }

  disconnect() {
    if (this.subscription) {
      this.subscription.unsubscribe()
    }
    if (this.consumer) {
      this.consumer.disconnect()
    }
  }

  connected() {
    // When we connect, send our presence
    console.log("ActionCable connected, sending appear")
    this.subscription.perform("appear", { user_id: this.userIdValue })
  }

  disconnected() {
    // Clean up on disconnect
    console.log("ActionCable disconnected")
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
