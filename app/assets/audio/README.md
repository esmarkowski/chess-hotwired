# Audio Assets for Chess Sound Effects

## Required Files

This directory needs two audio files:

1. **move.mp3** - Plays when a valid move is made
   - Format: MP3
   - Duration: 0.1-0.3 seconds
   - Volume: Normalized to -6dB to -3dB
   - File size: < 50KB
   - Sound: Pleasant click/clack

2. **invalid.mp3** - Plays when an invalid move is attempted
   - Format: MP3
   - Duration: 0.1-0.3 seconds
   - Volume: Normalized to -6dB to -3dB
   - File size: < 50KB
   - Sound: Subtle error buzz/beep

## Recommended Sources

### Free Sound Libraries (Royalty-Free)
- **Freesound.org** - Creative Commons sounds (requires attribution)
- **Mixkit.co** - Free, no attribution required
- **Zapsplat.com** - Free with attribution
- **Kenney.nl** - Public domain game assets

### Search Terms
- Move sound: "chess piece", "wood click", "piece move", "game click"
- Invalid sound: "error beep", "buzz", "wrong", "negative beep"

## Licensing Requirements

All audio files must be:
- Public domain (CC0), OR
- Creative Commons licensed with proper attribution, OR
- Purchased with commercial use rights

Document the license and attribution requirements in this file once audio is sourced.

## Current Status

✅ **PLACEHOLDER FILES CREATED**: Basic audio files have been generated for testing.

**Current files:**
- `move.mp3` - 440Hz sine wave tone (0.1 seconds, 2.5KB)
- `invalid.mp3` - 220Hz sine wave tone (0.1 seconds, 2.5KB)

These are functional but basic. For production, consider replacing with:
- More pleasant/professional sounds
- Sounds that match the chess theme better
- Properly licensed audio from sound libraries

## License Information

**move.mp3:**
- Source: Generated using ffmpeg sine wave generator
- License: Public Domain (generated procedurally)
- Attribution: None required

**invalid.mp3:**
- Source: Generated using ffmpeg sine wave generator
- License: Public Domain (generated procedurally)
- Attribution: None required

## Replacement Recommendations

While the current placeholder sounds are functional, consider sourcing better audio:
1. Search sound libraries (listed above) for "chess piece" and "error beep"
2. Choose sounds that are pleasant and not annoying with repeated play
3. Ensure proper licensing for commercial use
4. Update this README with new license information 
