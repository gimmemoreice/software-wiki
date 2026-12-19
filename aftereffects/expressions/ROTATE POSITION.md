# Rotate Position

Distributes layers around a circle by index and rotates them over time. On `Controller`, set `Radius`, `Speed` in degrees per second, and `Angle Control` for the starting angle.

```js
Radius = thisComp.layer("Controller").effect("Radius")("Slider");
Speed = thisComp.layer("Controller").effect("Speed")("Slider");
AngleControl = thisComp.layer("Controller").effect("Angle Control")("Angle");
center = [0,0];
n = thisComp.numLayers-1;
h = 360;


distribution = h - (h/n*index); 
RotationOffset = distribution+thisComp.layer("Controller").effect("Angle Control")("Angle");
angle = time * Speed + RotationOffset;
x = Radius * Math.cos(degreesToRadians(angle));
z = Radius * Math.sin(degreesToRadians(angle)); 

add(center, [x,z,0]);
```
