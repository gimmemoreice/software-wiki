# Color Sampling

## Sample at layer position

Apply to a color property. The sample uses Position directly, so the coordinates must align with the `colourMap` layer’s pixel grid.

```js
target = thisComp.layer("colourMap");
target.sampleImage([transform.position[0], transform.position[1]], [2, 2]);
```

## Sample by shape group

Reads the numbered `Group 1`, `Group 2` or similar ancestor three levels up, then samples `Colors` at that group’s position. Check the hierarchy and coordinate alignment first.

```js
x = content("Group " + parseInt(thisProperty.propertyGroup(3).name.split(" ")[1], 10))
  .transform.position[0];
y = content("Group " + parseInt(thisProperty.propertyGroup(3).name.split(" ")[1], 10))
  .transform.position[1];

thisComp.layer("Colors").sampleImage([x, y], [2, 2]);
```
