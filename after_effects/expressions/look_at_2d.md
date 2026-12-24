# 2D Look At

## Calculate rotation using `sub()`

Apply to Rotation to aim the positive X axis at `lookAtme`. Both layers need positions in the same coordinate space.

```js
this_point = thisComp.layer("lookAtme").position;
that_point = position;
delta = sub(this_point, that_point);
angle = Math.atan2(delta[1], delta[0]);
ang = radiansToDegrees(angle);
ang % 360;
```

## Calculate rotation using vector subtraction

Targets `selectedObject` directly. Add a fixed angle if the artwork faces a different direction.

```js
p1 = thisComp.layer("selectedObject").transform.position;
p2 = transform.position;

p = p1 - p2;

radiansToDegrees(Math.atan2(p[1], p[0]));
```
