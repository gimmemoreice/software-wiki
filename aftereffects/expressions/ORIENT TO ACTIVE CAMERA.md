# Orient to Active Camera

Apply to a 3D layer’s Orientation. The layer follows the active camera’s forward direction so multiple layers stay parallel.

```js
C = thisComp.activeCamera;

V = C.toWorldVec([0, 0, 1]);
P = toWorld(anchorPoint);
lookAt(P, P + V);
```
