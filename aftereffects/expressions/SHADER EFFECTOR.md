# Shader Effector

Apply to 2D Scale. The expression passes the anchor point’s comp coordinates directly to `sampleImage`, which expects layer coordinates. Use a comp-sized `matte-scale` layer aligned with the comp. Its sampled lightness sets both scale axes. Black gives 0%, white gives 100%.

```js
sampleSize = [1,1];
target = thisComp.layer("matte-scale"); // Layer to take color values from
samplePos = thisLayer.toComp(anchorPoint);
rgb = target.sampleImage(samplePos, sampleSize, true, time);
hsl = rgbToHsl(rgb);
s = hsl[2]*100;

[s, s]
```
