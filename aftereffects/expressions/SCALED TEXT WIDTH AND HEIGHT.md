# Scaled Text Width and Height

Replace `Layer Name` with the name of your text layer. Each expression measures one dimension using the layer’s own scale. Parent transforms and rotation are excluded.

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

Multiplies the text bounds’ height by the layer’s vertical scale. An 80 px line at 50% vertical scale measures 40 px.

```js
targetLayer = thisComp.layer("Layer Name");
h = targetLayer.sourceRectAtTime().height;
s = targetLayer.transform.scale[1];
p = (s - 100)* .01;
finalSize = h + p * h;
finalSize
```
