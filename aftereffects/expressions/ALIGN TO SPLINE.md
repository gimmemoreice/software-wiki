# Align to Spline

Replace the layer name with the layer containing `Mask 1`. Index 1 samples 10% of the path length. Index 10 and higher sample the endpoint. The result is in mask-layer coordinates, so align the coordinate spaces before applying it directly to Position.

```js
pos = linear(index, 0, 10, 0, 1); // 10 is total number elements you want on the path

myPath = thisComp.layer("insert layer name here").mask("Mask 1").maskPath;

myPath.pointOnPath(percentage = pos, t = time);
```
