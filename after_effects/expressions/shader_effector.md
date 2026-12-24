# Shader Effector

Apply to 2D Scale. The expression converts the anchor point to the local coordinates of a separate 2D layer named `matte-scale`. Sampled lightness drives both axes from 0% for black to 100% for white.

```js
var matte = thisComp.layer("matte-scale");
var pos = matte.fromComp(thisLayer.toComp(anchorPoint));
var color = matte.sampleImage(pos, [1, 1], true, time);
var amount = rgbToHsl(color)[2] * 100;
[amount, amount];
```
