# Color by Layer Name

Uses the part of the layer name before the first underscore to select a Color Control on `CONTROLLER`. For example, `red_title` selects `color_red`.

```js
thisComp.layer("CONTROLLER").effect("color_" + name.split("_")[0])("Color")
```
