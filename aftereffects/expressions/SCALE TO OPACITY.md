# Scale to Opacity

Apply to Opacity. At the default multiplier, uniform 10% scale preserves the original opacity and 5% scale gives one quarter. The “Timed fade out” variant uses the same multiplication in a different order. Animate Scale to time the fade.

```js
percentage = 0.01;
s1 = transform.scale[0];
s2 = transform.scale[1];

transform.opacity * (s1 * s2) * percentage;
```
