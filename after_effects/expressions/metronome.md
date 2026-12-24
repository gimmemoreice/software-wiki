# Metronome

Outputs a short pulse of 20 on each beat and 0 between beats. At 120 BPM, the pulse lasts 0.05 seconds and repeats twice per second.

```js
loopTime = 1; // Time in seconds for each metronome beat
bpm = 120; // Beats per minute
soundDuration = 0.05; // Duration of each sound in seconds

beatDuration = loopTime / (bpm / 60); // Duration of each beat in seconds

startTime = beatDuration - soundDuration;
timeOffset = time - soundDuration + loopTime;

(timeOffset % beatDuration >= startTime) && (timeOffset % beatDuration <= startTime + soundDuration) ? 20 : 0
```
