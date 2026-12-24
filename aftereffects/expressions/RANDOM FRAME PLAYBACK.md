# Random Frame Playback

Seeds the random values once per whole second and requests a sampling rate between 1 and 5 fps. The last line treats the layer’s in and out times as frame numbers. At 24 fps, inputs of 0 and 10 span only 10 frame intervals. For a full source clip starting at zero, choose a time in source seconds instead.

```js
seed = Math.floor(time);
seedRandom(seed, true);
posterizeTime(random(1, 5));
framesToTime(random(thisLayer.inPoint, thisLayer.outPoint));
```
