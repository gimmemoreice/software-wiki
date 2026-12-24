# Rotate Position

Apply to Position on consecutive unparented layers. Set `first` and `count` to the starting layer index and the number of orbiting layers. On a separate `Controller` layer, add sliders named `Radius` and `Speed` (degrees per second) plus an Angle Control. The orbit starts with its center at the top-left corner of the comp. Edit `center` to move it. A 3D layer keeps its Z position.

```js
var first = 1;
var count = 8;
var center = [0, 0];
var ctrl = thisComp.layer("Controller");
var radius = ctrl.effect("Radius")("Slider").value;
var speed = ctrl.effect("Speed")("Slider").value;
var offset = ctrl.effect("Angle Control")("Angle").value;
var angle = degreesToRadians(time * speed + offset - 360 * (index - first) / count);
var x = center[0] + radius * Math.cos(angle);
var y = center[1] + radius * Math.sin(angle);
value.length === 3 ? [x, y, value[2]] : [x, y];
```
