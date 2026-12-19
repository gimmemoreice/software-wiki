# Random Frame Playback

Chooses a random playback time and holds it at a variable frame rate. For Time Remap, check the range first. The layer’s in and out points are in seconds, but `framesToTime` expects frames.

```js
seed = Math.floor(time);
seedRandom(seed, true);
posterizeTime(random(1, 5));
framesToTime(random(thisLayer.inPoint, thisLayer.outPoint));
```
