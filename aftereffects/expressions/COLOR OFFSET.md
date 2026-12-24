# Color Offset

The intended palette index is the slider offset plus the layer number, wrapped at `limit`. **The layer name is a string.** For numeric addition, use `Number(thisLayer.name)` when assigning `offsetColor`. Otherwise an offset of 1 and a layer named 2 can produce 12 before the modulo operation.

Name the layers `0` through `N-1`. On a null named `CONTROLLER`, add Color Controls named `color0`, `color1`, and so on. Set the `limit` slider to the color count and animate `colorOffset` in whole steps from 0 through `N-1`. Apply to Fill Color.

```js
limit = thisComp.layer("CONTROLLER").effect("limit")("Slider");
offsetColor = thisLayer.name;
c = (thisComp.layer("CONTROLLER").effect("colorOffset")("Slider") + offsetColor) % limit;
thisComp.layer("CONTROLLER").effect("color"+c)("Color");
```
