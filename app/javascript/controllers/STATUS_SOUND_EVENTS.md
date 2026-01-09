# Status Sound Events - TODO

This document tracks where we need to dispatch sound events for game status changes (check, checkmate, stalemate).

## Events to Dispatch

### Check Events
- `chess:check-white` - When white player is in check
- `chess:check-black` - When black player is in check

### Checkmate Events
- `chess:checkmate-white` - When white wins by checkmate
- `chess:checkmate-black` - When black wins by checkmate

### Stalemate Event
- `chess:stalemate` - When game ends in stalemate

## Where to Dispatch

These events should be dispatched when the board updates after a move, detecting the new game status.

### Option 1: In Turbo Stream Update (Recommended)

The game status changes are broadcasted via Turbo Streams. We can listen for these updates.

**Location**: `app/javascript/controllers/board_controller.js`

Add a Turbo stream listener:

```javascript
connect() {
  // ... existing code ...
  
  // Listen for Turbo Stream renders (board updates)
  this.boundStreamRender = this.onTurboStreamRender.bind(this)
  document.addEventListener('turbo:before-stream-render', this.boundStreamRender)
}

disconnect() {
  // ... existing code ...
  
  if (this.boundStreamRender) {
    document.removeEventListener('turbo:before-stream-render', this.boundStreamRender)
  }
}

onTurboStreamRender(event) {
  // After render, check for game status changes
  setTimeout(() => {
    this.checkGameStatus()
  }, 100)
}

checkGameStatus() {
  // Look for status indicators in the DOM
  const checkIndicator = document.querySelector('.turn-indicator__check')
  const checkmateIndicator = document.querySelector('.turn-indicator__game-over')
  const stalemateIndicator = document.querySelector('.turn-indicator__game-over')
  
  // Determine which player's turn it is (who is in check/checkmated)
  const turnText = document.querySelector('.turn-indicator__player')?.textContent
  const isWhiteTurn = turnText?.toLowerCase().includes('white')
  const isBlackTurn = turnText?.toLowerCase().includes('black')
  
  if (checkmateIndicator && checkmateIndicator.textContent.includes('Checkmate')) {
    // Opposite player won (if it's white's turn, black won)
    if (isWhiteTurn) {
      document.dispatchEvent(new CustomEvent('chess:checkmate-black'))
    } else {
      document.dispatchEvent(new CustomEvent('chess:checkmate-white'))
    }
  } else if (stalemateIndicator && stalemateIndicator.textContent.includes('Stalemate')) {
    document.dispatchEvent(new CustomEvent('chess:stalemate'))
  } else if (checkIndicator) {
    // Player whose turn it is, is in check
    if (isWhiteTurn) {
      document.dispatchEvent(new CustomEvent('chess:check-white'))
    } else {
      document.dispatchEvent(new CustomEvent('chess:check-black'))
    }
  }
}
```

### Option 2: In Move Service Response

Parse the JSON response from the move submission to detect status.

**Location**: `app/javascript/controllers/board_controller.js` - `submitMove()` method

After form submission, listen for the response and dispatch events based on status.

### Option 3: Server-Side Broadcast

Have the server explicitly broadcast sound events via Turbo Streams.

**Location**: `app/controllers/moves_controller.rb`

After successful move, broadcast sound events:

```ruby
def create
  result = Games::SubmitMove.call(...)
  
  # Broadcast sound events based on game status
  case current_game.status
  when "check"
    # Determine which player is in check
    position = Chess::Position.from_fen(current_game.fen)
    side_in_check = position.side_to_move
    Turbo::StreamsChannel.broadcast_append_to(
      current_game,
      target: "game-sounds",
      html: sound_event_tag(side_in_check == :white ? "check-white" : "check-black")
    )
  when "checkmate"
    winner = current_game.result == "1-0" ? "white" : "black"
    # broadcast checkmate sound
  when "stalemate"
    # broadcast stalemate sound
  end
  
  # ... rest of response
end
```

## Current Status

**Not Yet Implemented**

The sound controller is ready to receive these events, but nothing is currently dispatching them.

## Recommended Implementation

**Use Option 1** (Turbo Stream listener in board controller):
- ✅ No server changes needed
- ✅ Works with existing Turbo Stream broadcasts
- ✅ Centralized in one place (board controller)
- ✅ Easy to test

## Testing

Once implemented, test by:

1. **Check**: Force opponent king into check → Hear check sound
2. **Checkmate**: Complete a checkmate → Hear victory sound  
3. **Stalemate**: Force stalemate position → Hear stalemate sound
4. **White vs Black**: Verify correct sound plays for each player

## Next Steps

1. Choose implementation approach (recommend Option 1)
2. Add code to board_controller.js
3. Test all scenarios
4. Update this document with final implementation details
