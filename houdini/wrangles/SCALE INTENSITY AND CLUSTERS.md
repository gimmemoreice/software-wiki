# Scale Intensity and Clusters

## Random scale

Multiplies `pscale` on a random subset of points. Set the fraction with `threshold` and change `seed` to reshuffle it.

```c
if(rand(@ptnum + chi('seed')) < chf('threshold')) {
    @pscale *= chf('pscale_mult');
}
```

## Grow intensity

Resets point scale to 1 and adds a random offset of up to 0.5 to `intensity`. The result stays between 0 and 1.

```c
@pscale = 1;
@intensity = clamp(fit01(rand(@ptnum),0,0.5) + chf('intensity'),0,1);
```

## Clusters from noise

Divides noise values into integer `species` IDs. For four clusters, values from 0 up to but excluding 1 map to IDs 0 through 3.

```c
i@species = int(floor(@noise * chi("numClusters")));
```
