# Align to Spline

Places each layer at a different point along `Mask 1` based on its index. Replace the layer name and adjust the upper index of 10 to fit your layout.

```js
pos = linear(index, 0, 10, 0, 1); // 10 is total number elements you want on the path

myPath = thisComp.layer("insert layer name here").mask("Mask 1").maskPath;

myPath.pointOnPath(percentage = pos, t = time);
```
