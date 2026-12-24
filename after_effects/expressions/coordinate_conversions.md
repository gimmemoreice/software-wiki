# Coordinate conversions (toComp, toWorld, fromComp)

Replace `< >` with the target layer name in the example you need.

## Anchor point to comp

Projects the target’s anchor point into comp coordinates. Use this to place a 2D marker over a moving layer.

```js
lay = thisComp.layer("< >");
lay.toComp(lay.transform.anchorPoint);
```

## Layer origin to comp

Projects the target’s local origin into the comp. For footage, this is the top-left corner even if you move the anchor point.

```js
L = thisComp.layer("< >");
L.toComp([0,0,0]);
```

## Anchor point to world

Returns the anchor point in world coordinates, including parent transforms. Moving the camera leaves this position unchanged.

```js
L = thisComp.layer("< >");
L.toWorld(L.anchorPoint);
```

## Target anchor point to local space

Converts the target’s anchor point into the current layer’s coordinates via comp space. Use it to position an effect point on this layer.

```js
target = thisComp.layer("< >");
fromComp(target.toComp(target.anchorPoint));
```
