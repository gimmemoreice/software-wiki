# Color Offset

Name layers 0 through N−1. On a null named `CONTROLLER`, add Color Controls named `color0`, `color1` and so on. Set a `limit` slider to the number of colors. Apply this to Fill Color. Each whole step of the `colorOffset` slider advances the palette by one, wrapping in either direction. A nonnumeric layer name keeps the original color.

```js
var ctrl = thisComp.layer("CONTROLLER");
var count = Math.max(1, Math.round(ctrl.effect("limit")("Slider").value));
var shift = Math.floor(ctrl.effect("colorOffset")("Slider").value);
var id = Number(thisLayer.name);
var slot = ((id + shift) % count + count) % count;
isNaN(id) || id % 1 !== 0 ? value : ctrl.effect("color" + slot)("Color").value;
```
