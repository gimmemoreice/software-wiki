# Align to Spline

Apply to 2D Position on consecutive layers. Set `first` to the first participating layer index and `count` to the number of layers. Put `Mask 1` on a separate 2D layer named `Path`. Open paths include both endpoints. Closed paths skip the duplicate endpoint. The result accounts for a 2D parent.

```js
var guide = thisComp.layer("Path");
var path = guide.mask("Mask 1").maskPath;
var first = 1;
var count = 10;
var steps = Math.max(1, path.isClosed() ? count : count - 1);
var u = clamp(index - first, 0, count - 1) / steps;
var point = guide.toComp(path.pointOnPath(u));
hasParent ? parent.fromComp(point) : point;
```
