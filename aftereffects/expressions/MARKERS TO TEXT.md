# Markers to Text

Apply to Source Text. Between two layer markers, the text displays the earlier marker’s comment. Place markers at the first frame and beyond the last visible frame so every displayed frame has a following marker.

```js
m = marker;
prev = 0;
next = 0;

if (m.numKeys > 1) {
  nearest = m.nearestKey(time);
  if (nearest.time <= time) {
    prev = nearest.index;
    if (prev < m.numKeys) next = prev + 1;
  } else {
    next = nearest.index;
    if (next > 1) prev = next - 1;
  }
  if (prev != 0 && next != 0) {
    thisLayer.marker.key(prev).comment;
  } else {
    value;
  }
} else {
  // Fewer than two markers
  value;
}
```
