# Move Between Positions

Apply to 2D Position to ease between random entries in `positions`. At `freq = 2`, a new destination is chosen every half second.

```js
freq = 2;
period = 1 / freq;
positions = [
  [100, 100],
  [200, 100],
  [100, 200],
  [200, 200]
];
seed = Math.floor(time * freq);
seedRandom(seed, true);
curDest = positions[Math.floor(random(positions.length))];
seedRandom(seed - 1, true);
prevDest = positions[Math.floor(random(positions.length))];
t = time % period;
ease(t, 0, period, prevDest, curDest);
```
