# Beam Effect

Draws an open path between two layer positions. Apply to a Path property and replace the two names with layers whose positions share the path’s coordinate space.

```js
obj1 = thisComp.layer("layername").position;
obj2 = thisComp.layer("layername").position;

createPath(points = [obj1, obj2], inTangents = [], outTangents = [], isClosed =  false);
```
