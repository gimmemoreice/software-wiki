# Color Sampling

## Sample at layer position

Apply to a color property on a 2D layer. The layer’s anchor point is converted to the local coordinates of a separate 2D layer named `colourMap`, so the map can move or scale.

```js
var target = thisComp.layer("colourMap");
var pos = target.fromComp(thisLayer.toComp(anchorPoint));
target.sampleImage(pos, [2, 2]);
```

## Sample by shape group

Apply to Fill Color inside a top-level group on a 2D shape layer. The third ancestor is the group. Convert its Position from shape-layer coordinates to the 2D `Colors` layer before sampling. Nested groups require additional transforms.

```js
var group = thisProperty.propertyGroup(3);
var target = thisComp.layer("Colors");
var pos = target.fromComp(thisLayer.toComp(group.transform.position.value));
target.sampleImage(pos, [2, 2]);
```
