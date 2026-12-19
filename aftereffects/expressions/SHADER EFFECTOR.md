# Shader Effector

Samples `matte-scale` at the layer’s anchor point and converts the sampled lightness to 2D Scale. Black gives 0%, white gives 100%.

```js
sampleSize = [1,1];
target = thisComp.layer("matte-scale"); // Layer to take color values from
samplePos = thisLayer.toComp(anchorPoint);
rgb = target.sampleImage(samplePos, sampleSize, true, time);
hsl = rgbToHsl(rgb);
s = hsl[2]*100;

[s, s]
```
