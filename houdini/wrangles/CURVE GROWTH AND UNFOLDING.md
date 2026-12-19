# Curve Growth and Unfolding

## Offset along a spline

Samples the curve at `curveu` multiplied by `grow`. Animating `grow` from 0 to 1 spreads the points from the start back along the curve.

```c
// Offsets points along original position of curveu (similar to a carve node)
@P = primuv(0, 'P', @primnum, f@curveu * chf('grow'));
```

## KineFX rig

Rotates each joint’s local transform around `N`. The `curveu` mask controls how far each joint turns. Animate `offset` to move the unfolding along the chain.

```c
// Rig KineFX (skeleton) spline with unfold. 
// Similar to connect nulls to parent in hierarchy

float angle = radians(chf('angle'));

float mask = f@curveu;
mask += chf('offset');
mask = clamp(mask, 0, 1);
mask = smooth(0, 1, mask, chf('rolloff'));

angle *= mask;

rotate(4@localtransform, angle, @N);
```

## Chain unfold

Rotates positions and normals progressively from minimum to maximum Z. Check the axis control before use. The snippet reads a scalar with `chf`, while an axis direction needs a vector such as `chv('axis')`.

```c
// Rotates points and normals multiplied by a gradient in Z

matrix m = ident();
vector mask = relpointbbox(0, @P);

rotate(m, radians(chf('rotate')) * mask.z, normalize(chf('axis')));

@P *= m;
@N *= m;
```
