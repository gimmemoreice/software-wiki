# Random Frame Playback

Apply to Time Remap on footage or a precomp. Each second after the layer’s in point gets one to five evenly spaced selections. Each selection picks a whole source frame, from the first through the last available frame. Adjacent selections can repeat.

```js
var elapsed = Math.max(0, time - inPoint);
var second = Math.floor(elapsed);
seedRandom(second, true);
var rate = Math.min(5, 1 + Math.floor(random(5)));
var slot = Math.floor((elapsed - second) * rate);
seedRandom(10000 + second * 5 + slot, true);
var dt = thisLayer.source.frameDuration;
var frames = Math.max(1, Math.round(thisLayer.source.duration / dt));
Math.min(frames - 1, Math.floor(random(frames))) * dt;
```
