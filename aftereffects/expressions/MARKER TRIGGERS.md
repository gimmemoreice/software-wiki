# Marker Triggers

Restarts a keyframed property at each composition marker. Start the action at comp time zero. Before the first marker the property holds its initial value.

```js
n = 0;
if (thisComp.marker.numKeys > 0) {
  n = thisComp.marker.nearestKey(time).index;
  if (thisComp.marker.key(n).time > time) {
    n--;
  }
}

if (n > 0) {
  t = time - thisComp.marker.key(n).time;
} else {
  t = 0;
}

valueAtTime(t);
```
