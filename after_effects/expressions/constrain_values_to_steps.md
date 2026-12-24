# Constrain Values to Steps

Rounds a numeric property to the nearest multiple of `stepSize`. With a step of 64, a value of 100 snaps to 128.

```js
stepSize = 64;
newValue = Math.round(value / stepSize) * stepSize;
newValue;
```
