# Random Values from Arrays

## Rotation

Picks one of four rotations in 90° increments. Uncomment `seedRandom` for a fixed choice per layer and adjust the random bound if the list changes.

```js
options = [0, 90, 180, 270];

//seedRandom(index, true);
r = Math.floor(random(4));
options[r];
```

## RGBA color

Chooses a four-channel color and converts values from 0 to 255 into the range 0 to 1. Keep the random bound equal to the palette size.

```js
options = [
  [120, 120, 120, 255],
  [0, 255, 0, 255],
  [0, 0, 255, 255]
];

//seedRandom(index, true);
r = Math.floor(random(3));
options[r] / 255;
```

## Uniform scale

Chooses one number from the array and applies it to both axes of 2D Scale.

```js
values = [100, 300, 500];
s = values[Math.floor(random() * values.length)];

[s, s];
```
