# Data Stream

## Rectangle setup

Create a layer named `controller`, add a Slider Control named `speed` and apply the following expressions to the rectangles.

**1. Shape Position** — Offset the shape by half its size on both axes to align the rectangle with the grid origin.

```js
content("Rectangle 1").content("Rectangle Path 1").size / 2
```

**2. Layer Y Position** — Separate the layer’s Position dimensions and apply this to Y Position. It spaces layers by one rectangle width and wraps them at the composition height.

```js
myWidth = content("Rectangle 1").content("Rectangle Path 1").size[0];
myPos = (index-1) * myWidth;
mySpeed = thisComp.layer("controller").effect("speed")("Slider") * myWidth;
y = myPos + mySpeed;
limit = thisComp.height;
y % limit;
```

## Speed controls

Apply one of these expressions to the `speed` slider on `controller`.

**Continuous** — Scroll smoothly at 25 rectangle widths per second.

```js
time * 25
```

**Stepped** — Advance by one rectangle width at a time, four times per second.

```js
Math.round(time * 4)
```
