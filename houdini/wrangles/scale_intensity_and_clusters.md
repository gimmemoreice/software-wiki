# Scale, Intensity and Clusters

## Randomize point scale

Multiplies `pscale` on a random subset of points. Set the fraction with `threshold` and change `seed` to reshuffle it.

```c
if(rand(@ptnum + chi('seed')) < chf('threshold')) {
    @pscale *= chf('pscale_mult');
}
```

## Grow intensity

Sets each point’s scale to 1. The new intensity is the `intensity` channel value plus a per-point random offset from 0 to 0.5, clamped to the range 0 to 1.

```c
@pscale = 1;
@intensity = clamp(fit01(rand(@ptnum),0,0.5) + chf('intensity'),0,1);
```

## Generate clusters from noise

Divides noise values into integer `species` IDs. For four clusters, values from 0 up to but excluding 1 map to IDs 0 through 3.

```c
i@species = int(floor(@noise * chi("numClusters")));
```
