# Offset Animation in Time

Samples another layer’s separated X Position with a delay based on this layer’s start time. Replace `YOU LAYER HERE` with the source layer name.

```js
delayFrames = timeToFrames(thisLayer.startTime);
delay = framesToTime(delayFrames);

thisComp.layer("YOU LAYER HERE").transform.xPosition.valueAtTime(time - delay);
```
