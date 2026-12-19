# Color Offset

Cycles numbered layers through a palette as `colorOffset` changes. Each layer starts at a different color and wraps around at `limit`.

Name the layers `0` through `N-1`. On a null named `CONTROLLER`, add Color Controls named `color0`, `color1`, and so on. Set the `limit` slider to the color count and animate `colorOffset` in whole steps from 0 through `N-1`. Apply to Fill Color.

```js
limit = thisComp.layer("CONTROLLER").effect("limit")("Slider");
offsetColor = thisLayer.name;
c = (thisComp.layer("CONTROLLER").effect("colorOffset")("Slider") + offsetColor) % limit;
thisComp.layer("CONTROLLER").effect("color"+c)("Color");
```
