# Loop Mask and Keyframes

## Loop from time zero

Wraps time at the last keyframe. Its time must be greater than zero.

```js
valueAtTime(time % key(numKeys).time);
```

## Ping-pong loop

Plays the keyed span backwards and forwards after the final keyframe.

```js
if (numKeys > 1 && time > key(numKeys).time) {
  t1 = key(1).time;
  t2 = key(numKeys).time;
  span = t2 - t1;
  delta = time - t2;
  seg = Math.floor(delta / span);
  t = delta % span;
  valueAtTime(seg % 2 ? t1 + t : t2 - t);
} else value;
```

## Normal loop

Repeats the span from the first keyframe to the last. Use on a Mask Path or another keyed property. Change `key(1)` to choose a later starting key.

```js
if (numKeys > 1 && time > key(numKeys).time) {
  t1 = key(1).time; // Choose the first key of the loop
  t2 = key(numKeys).time;
  span = t2 - t1;
  delta = time - t2;
  t = delta % span;
  valueAtTime(t1 + t);
} else value;
```

**Ping-pong and normal loop expressions adapted from** [Dan Ebberts — MotionScript](https://www.motionscript.com/).
