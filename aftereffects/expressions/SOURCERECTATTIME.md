# sourceRectAtTime

Use these measurements for text or shape layers in their own coordinate space.

## Width

Returns the width of the current layer’s content in pixels before layer transforms. Use it to size a text background horizontally.

```js
sourceRectAtTime().width
```

## Height

Returns the height of the current layer’s content in pixels before layer transforms. Use it to adjust a background as lines of text are added.

```js
sourceRectAtTime().height
```
