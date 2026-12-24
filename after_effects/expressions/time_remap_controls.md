# Time Remap Controls

## Skip every nth frame

Apply to Time Remap. Set `n` to an integer above 1 and `frameToSkip` from 0 to n − 1. The defaults play source frames 1, 3, 5 and so on. The calculation uses comp time and frame rate, so it assumes a layer starting at time zero and matching source and comp frame rates.

```js
n = 2; // skip every nth frame
frameToSkip = 0; // 0,1,2 ...n-1
currFrame = Math.round(time / thisComp.frameDuration);
currFrame += Math.floor((currFrame - frameToSkip) / (n - 1)) + 1;
framesToTime(currFrame);
```

## Scrub with an angle

Add an Angle Control. Each turn covers the source duration and wraps to the start at 360°. Negative angles wrap backwards.

```js
rotator = effect("Angle Control")("Angle") % 360;
duration = thisLayer.source.duration;
rotFactor = duration / 360;

if (rotator < 0) {
  rotator = 360 + rotator;
}

rotator * rotFactor;
```
