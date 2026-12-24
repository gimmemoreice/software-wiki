# Circular Motion

## Orbit a fixed center

Apply to 2D Position. Replace the five `your…` placeholders with the radius, starting angle in degrees, revolution time in seconds and center coordinates.

```js
radius = yourRadius;
startAngle = degreesToRadians(yourStartAngle); // yourStartAngle in degrees
T = yourTimeToCompleteOneRevolution; // in seconds
angularSpeed = (2 * Math.PI) / T;
xT = yourCenterX + radius * Math.cos(angularSpeed * time + startAngle);
yT = yourCenterY + radius * Math.sin(angularSpeed * time + startAngle);

[xT, yT];
```

## Orbit the current position

Offsets the original Position by a circle of radius `amp` pixels. Set `sP` in radians per second.

```js
amp = 360;
sP = 1;

xP = value[0] - Math.cos(time * sP) * amp;
yP = value[1] - Math.sin(time * sP) * amp;

[xP, yP];
```
