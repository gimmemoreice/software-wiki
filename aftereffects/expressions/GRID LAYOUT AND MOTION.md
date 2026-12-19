# Grid Layout and Motion

## Follow a leader

Place `rectangle 1` manually. Duplicate it as `rectangle 2`, `rectangle 3` and so on. Apply to the duplicates’ 2D Position for five columns spaced 200 px apart.

```js
objNum = 5; //number of objects in a line
pos = thisComp.layer("rectangle 1").transform.position; //leader's position
num = parseInt(name.split(" ")[1]) - 1;
repeatX = num % objNum;
repeatY = Math.floor(num / objNum);
gapX = 200; //pixel
gapY = 200; //pixel
x = gapX * repeatX;
y = gapY * repeatY;
pos + [x, y];
```

## Arrange by layer index

Uses ten columns with spacing derived from comp height. Layer order determines each cell.

```js
col = (thisLayer.index - 1) % 10;
row = Math.floor((thisLayer.index - 1) / 10);
spacing = thisComp.height / 12;
pos = [
  thisComp.width / 2 + (col - 5) * spacing,
  thisComp.height / 2 + (row - 5) * spacing
];
```

## Travel between random cells

Moves horizontally, pauses, then moves vertically and pauses again. Keep `gridRate` and `holdTime` positive so the loop advances.

```js
origin = [10, 10]; //upper left hand corner of grid
dimX = 8; //number of columns
dimY = 6; //number of rows
gap = 20; // distance between cells (pixels)
gridRate = 300; //speed (pixels per second)
holdTime = 0.2; //(seconds)

end = 0;
j = 0;

while (time >= end) {
  seedRandom(j, true);
  startX = Math.floor(random(dimX)) * gap + origin[0];
  startY = Math.floor(random(dimY)) * gap + origin[1];
  j += 1;
  seedRandom(j, true);
  start = end;
  endX = Math.floor(random(dimX)) * gap + origin[0];
  endY = Math.floor(random(dimY)) * gap + origin[1];
  deltaX = Math.abs(endX - startX);
  deltaY = Math.abs(endY - startY);

  end += (deltaX + deltaY) / gridRate + 2 * holdTime;
}

p1 = start + deltaX / gridRate;
p2 = p1 + holdTime;
p3 = p2 + deltaY / gridRate;

if (time < p1) {
  ease(time, start, p1, [startX, startY], [endX, startY]);
} else if (time < p2) {
  [endX, startY];
} else if (time < p3) {
  ease(time, p2, p3, [endX, startY], [endX, endY]);
} else {
  [endX, endY];
}
```
