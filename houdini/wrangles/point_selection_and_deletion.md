# Point Selection and Deletion

## Select by number

Adds the point matching `point_to_add` to the `selected_point` group in a Point Wrangle.

```c
int pointToAdd = chi("point_to_add");

if (pointToAdd == @ptnum){
    setpointgroup(0, "selected_point", @ptnum, 1);
}
```

## Delete points randomly

Removes points whose random value falls below `threshold`. A threshold of 0.25 removes roughly a quarter. Change `seed` for a different selection.

```c
float threshold = chf("threshold");
int seed = chi("seed");

if (rand(@ptnum + seed) < threshold){
    removepoint(0, @ptnum);
}
```
