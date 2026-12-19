# Time Remap Rig

Maps a slider from 0 to 100 across three Time Remap keyframes. The middle keyframe lands at 50. Replace the placeholder with your slider reference.

```js
s = <insert your slider controller here>;

left = thisProperty.key(1);
center = thisProperty.key(2);
right = thisProperty.key(3);

if (s <= 50) {
	linear (s, 0, 50, left, center);
} else {
	linear (s, 50, 100, center, right);
};
```
