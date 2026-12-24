# Point Orientation and Normals

## Apply a random rotation

Builds `orient` from each point’s normal and up vector, then adds a random local rotation around `axis`. Set `angle` in degrees.

```c
p@orient = quaternion(maketransform(@N, @up));

float angle = radians(chf("angle"));
vector axis = normalize(chv("axis"));
float randomAngle = fit01(rand(@ptnum), 0, angle);

vector4 rotation = quaternion(randomAngle, axis);

p@orient = qmultiply(p@orient, rotation);
```

## Blend directions

Blends `N` toward `N2` as `mix` moves from 0 to 1. The resulting vector can change length.

```c
v@N = lerp(v@N, v@N2, chf('mix'));
```

## Perpendicular direction

Saves the original normal as `up` and computes a new normal perpendicular to it and the Z axis. Parallel inputs produce a zero vector.

```c
v@up = @N;
@N = normalize(cross(@N, {0,0,1}));
```
