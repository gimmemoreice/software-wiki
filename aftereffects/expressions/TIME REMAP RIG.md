# Time Remap Rig

Add a **Slider Control** to the same layer and apply this expression to **Time Remap** with at least three keyframes. Slider values of 0, 50 and 100 select the first, second and third keyframe values. Intermediate values blend linearly between them.

```js
s = effect("Slider Control")("Slider").value;

left = thisProperty.key(1).value;
center = thisProperty.key(2).value;
right = thisProperty.key(3).value;

if (s <= 50) {
	linear (s, 0, 50, left, center);
} else {
	linear (s, 50, 100, center, right);
};
```
