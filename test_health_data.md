# VitalHue Test Health Data Guide

## Quick Test Data Values

### For CALM State (Blue gradient)
- Heart Rate: 65-75 BPM
- Steps: 6,543
- Sleep: 7.5 hours

### For ELEVATED State (Orange gradient)  
- Heart Rate: 85-95 BPM
- Steps: 8,234
- Sleep: 6.2 hours

### For HIGH State (Red gradient)
- Heart Rate: 110+ BPM
- Steps: 3,456
- Sleep: 5.1 hours

## How to Add in Simulator

1. Open Health app in simulator
2. Browse → Category → Add Data
3. Enter values with current date/time
4. Test VitalHue app

## Expected Results

- **< 80 BPM** → Calm (blue, slow pulse)
- **80-100 BPM** → Elevated (orange, medium pulse)  
- **> 100 BPM** → High (red, fast pulse)
