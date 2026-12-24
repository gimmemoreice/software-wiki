# Scaled Text Width and Height

Replace `Layer Name` with your text layer. Both original snippets use curly quotes and an en dash. Change these to straight quotes and a minus sign before pasting into After Effects.

## Width

Multiplies the text bounds’ width by the layer’s horizontal scale. A 200 px line at 150% scale measures 300 px.

```js
targetLayer = thisComp.layer("Layer Name");
w = targetLayer.sourceRectAtTime().width;
s = targetLayer.transform.scale[0];
p = (s - 100)* .01;
finalSize = w + p * w;
finalSize
```

## Height

Uses vertical scale to calculate the displayed text height. In the original below, replace `w` with `h` in the `finalSize` calculation before use.

```js
targetLayer = thisComp.layer("Layer Name");
h = targetLayer.sourceRectAtTime().height;
s = targetLayer.transform.scale[1];
p = (s - 100)* .01;
finalSize = h + p * h;
finalSize
```
