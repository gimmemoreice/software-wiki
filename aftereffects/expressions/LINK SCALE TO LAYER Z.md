# Link Scale to Layer Z

Adjusts X and Y Scale using the distance to `CAMERA` and its zoom. This helps a 3D layer keep its apparent size as it moves along the camera axis.

```js
c = thisComp.layer("CAMERA");  
point1 = toWorld(anchorPoint);
point2 = c.toWorld([0,0,0]);

d = length(point1, point2);  
s = (d/c.zoom) * 100;  
[s, s, 100]
```
