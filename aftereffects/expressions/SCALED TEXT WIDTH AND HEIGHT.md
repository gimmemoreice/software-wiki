# Scaled Text Width and Height

Replace `Layer Name` with your text layer’s name. Each expression multiplies the content bounds by the layer’s scale on the corresponding axis, excluding rotation and parent transforms. For example, a 200 px line at 150% horizontal scale measures 300 px.

**Width**

```js
targetLayer = thisComp.layer("Layer Name");
w = targetLayer.sourceRectAtTime().width;
s = targetLayer.transform.scale[0];
p = (s - 100)* .01;
finalSize = w + p * w;
finalSize
```

**Height**

```js
targetLayer = thisComp.layer("Layer Name");
h = targetLayer.sourceRectAtTime().height;
s = targetLayer.transform.scale[1];
p = (s - 100)* .01;
finalSize = h + p * h;
finalSize
```
