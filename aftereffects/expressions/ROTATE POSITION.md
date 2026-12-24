# Rotate Position

Offsets layers around the origin in the XY plane with Z fixed at zero. The expression divides the circle into one fewer slot than the total layer count. Put the controller last and use one animated layer per slot. On `Controller`, set `Radius`, `Speed` in degrees per second, and `Angle Control` for the starting angle.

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
