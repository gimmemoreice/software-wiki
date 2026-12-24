# Coordinate Conversions

Replace `< >` with the target layer name in the example you need.

## Convert an anchor point to comp space (`toComp`)

Projects the target’s anchor point into comp coordinates. Use this to place a 2D marker over a moving layer.

```js
lay = thisComp.layer("< >");
lay.toComp(lay.transform.anchorPoint);
```

## Convert a layer origin to comp space (`toComp`)

Projects the target’s local origin into the comp. For footage, this is the top-left corner even if you move the anchor point.

```js
L = thisComp.layer("< >");
L.toComp([0,0,0]);
```

## Convert an anchor point to world space (`toWorld`)

Returns the anchor point in world coordinates, including parent transforms. Moving the camera leaves this position unchanged.

```js
L = thisComp.layer("< >");
L.toWorld(L.anchorPoint);
```

## Convert a target anchor point to local space (`fromComp`)

Converts the target’s anchor point into the current layer’s coordinates via comp space. Use it to position an effect point on this layer.

```js
target = thisComp.layer("< >");
fromComp(target.toComp(target.anchorPoint));
```
