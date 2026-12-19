# Data Stream

Use the first two expressions to lay out the rectangles, then choose continuous or stepped motion for the controller.

## Shape position

Offsets the shape by half its rectangle size on both axes. Apply to the shape’s Position to align a centered rectangle with the grid origin.

```js
content("Rectangle 1").content("Rectangle Path 1").size / 2
```

## Layer Y position

Spaces layers by one rectangle width and wraps their Y positions at the comp height. Apply to separated Y Position. Add a `speed` slider to `controller` and choose one of the two expressions below.

```js
myWidth = content("Rectangle 1").content("Rectangle Path 1").size[0];
myPos = (index-1) * myWidth;
mySpeed = thisComp.layer("controller").effect("speed")("Slider") * myWidth;
y = myPos + mySpeed;
limit = thisComp.height;
y % limit;
```

## Continuous speed

Apply to `speed` for smooth scrolling at 25 rectangle widths per second.

```js
time * 25
```

## Stepped speed

Apply to `speed` to advance by one rectangle width at a time, four times per second.

```js
Math.round(time * 4)
```
