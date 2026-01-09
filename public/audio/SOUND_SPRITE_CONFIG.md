# Sound Sprite Configuration Guide

Your chess game uses a **sound sprite** - a single audio file (`lovelyday.mp3`) containing multiple sounds at different time positions.

## How It Works

Instead of loading separate MP3 files for each sound effect, the game:
1. Loads one audio file once
2. Plays different sections by jumping to specific timestamps
3. Stops playback after a set duration

This is more efficient and faster than loading multiple files.

## Configuration Location

Edit sound timings in: **`app/views/games/show.html.slim`** (line 1)

## All Available Sounds

| Sound | When It Plays | Data Attributes |
|-------|---------------|-----------------|
| **Move** | Valid move made | `data-sound-move-start-value`<br>`data-sound-move-duration-value` |
| **Invalid** | Invalid move attempt | `data-sound-invalid-start-value`<br>`data-sound-invalid-duration-value` |
| **Check (White)** | White player in check | `data-sound-check-white-start-value`<br>`data-sound-check-white-duration-value` |
| **Check (Black)** | Black player in check | `data-sound-check-black-start-value`<br>`data-sound-check-black-duration-value` |
| **Checkmate (White)** | White wins by checkmate | `data-sound-checkmate-white-start-value`<br>`data-sound-checkmate-white-duration-value` |
| **Checkmate (Black)** | Black wins by checkmate | `data-sound-checkmate-black-start-value`<br>`data-sound-checkmate-black-duration-value` |
| **Stalemate** | Game ends in stalemate | `data-sound-stalemate-start-value`<br>`data-sound-stalemate-duration-value` |

## How to Configure

### Step 1: Find Your Sound Positions

Open `lovelyday.mp3` in an audio editor (Audacity, GarageBand, etc.) or media player that shows timestamps.

Identify where each sound is located. For example:
- Move sound: 0.0 - 0.3 seconds
- Invalid sound: 0.5 - 0.8 seconds
- Check (white): 1.2 - 1.6 seconds
- Check (black): 2.0 - 2.4 seconds
- Checkmate (white): 3.0 - 4.2 seconds
- Checkmate (black): 5.0 - 6.2 seconds
- Stalemate: 7.0 - 8.0 seconds

### Step 2: Update Configuration

Edit `app/views/games/show.html.slim` line 1. Find the data attributes and update the values:

```slim
data-sound-move-start-value="0"          # Move sound starts at 0 seconds
data-sound-move-duration-value="0.3"     # Plays for 0.3 seconds

data-sound-invalid-start-value="0.5"     # Invalid sound starts at 0.5 seconds
data-sound-invalid-duration-value="0.3"  # Plays for 0.3 seconds

data-sound-check-white-start-value="1.2" # White check at 1.2 seconds
data-sound-check-white-duration-value="0.4" # Plays for 0.4 seconds

data-sound-check-black-start-value="2.0" # Black check at 2.0 seconds
data-sound-check-black-duration-value="0.4" # Plays for 0.4 seconds

# ... and so on for all sounds
```

### Step 3: Test

1. Restart your server: `bin/dev`
2. Play a game and trigger each sound:
   - Make a valid move → Move sound
   - Try moving opponent's piece → Invalid sound
   - Put opponent in check → Check sound
   - Achieve checkmate → Checkmate sound
   - Force stalemate → Stalemate sound

### Step 4: Fine-Tune

If a sound:
- **Starts too early/late**: Adjust the `*-start-value`
- **Cuts off too soon**: Increase the `*-duration-value`
- **Plays too long**: Decrease the `*-duration-value`

## Example Configuration

Here's a complete example with different timing:

```slim
data-sound-sprite-url-value="/audio/lovelyday.mp3"
data-sound-move-start-value="0"
data-sound-move-duration-value="0.25"
data-sound-invalid-start-value="0.8"
data-sound-invalid-duration-value="0.35"
data-sound-check-white-start-value="2.1"
data-sound-check-white-duration-value="0.6"
data-sound-check-black-start-value="3.5"
data-sound-check-black-duration-value="0.6"
data-sound-checkmate-white-start-value="5.0"
data-sound-checkmate-white-duration-value="1.5"
data-sound-checkmate-black-start-value="7.2"
data-sound-checkmate-black-duration-value="1.5"
data-sound-stalemate-start-value="9.5"
data-sound-stalemate-duration-value="1.2"
```

## Default Values

If you don't specify a value, these defaults are used:

- Move: 0s start, 0.3s duration
- Invalid: 0.5s start, 0.3s duration
- Check (White): 1.0s start, 0.5s duration
- Check (Black): 1.5s start, 0.5s duration
- Checkmate (White): 2.0s start, 1.0s duration
- Checkmate (Black): 3.0s start, 1.0s duration
- Stalemate: 4.0s start, 1.0s duration

## Tips

- **Precision**: Use decimals for precise timing (e.g., `1.25` seconds)
- **Buffer**: Add 0.1s buffer between sounds to avoid overlap
- **Testing**: Test each sound individually before playing a full game
- **Audio Editor**: Use Audacity (free) to visualize exact timestamps
- **Format**: Times are in **seconds** (not milliseconds)

## Troubleshooting

**Sound doesn't play:**
- Check that the start value is within the audio file length
- Verify the file path is correct: `/audio/lovelyday.mp3`
- Check browser console for errors

**Sound cuts off:**
- Increase the duration value
- Make sure duration + start time doesn't exceed file length

**Wrong sound plays:**
- Double-check your start time values
- Make sure there's buffer space between sounds in the sprite

**Sound overlaps with previous sound:**
- Ensure start times don't overlap
- Add at least 0.1s between adjacent sounds

## Advanced: Creating Your Own Sound Sprite

To create a custom sound sprite:

1. **Collect sounds**: Get all your sound effects (7 total needed)
2. **Use audio editor**: Open Audacity or similar
3. **Arrange sounds**: Place them in sequence with gaps
4. **Note timestamps**: Write down start time of each sound
5. **Export**: Save as MP3
6. **Update config**: Use your noted timestamps in the configuration

Example arrangement:
```
[Move] [silence] [Invalid] [silence] [CheckW] [silence] [CheckB] [silence] [MateW] [silence] [MateB] [silence] [Stale]
0s     0.3s      0.5s      0.8s      1.0s     1.5s      2.0s     2.5s      3.0s    4.0s      5.0s    6.0s      7.0s
```
