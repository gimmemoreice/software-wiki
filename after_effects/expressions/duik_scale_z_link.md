# Duik Scale Z-Link

Scales all three axes in proportion to the distance from `Camera 1`. At the reference distance of 1,867 units, the `Scale Z-Link` control gives the scale percentage.

```js
/*== Duik: scale Z-link ==*/
var sca = effect("Scale Z-Link")(1);
var C = thisComp.layer("Camera 1").position;
var O = thisLayer.toWorld(thisLayer.anchorPoint);
var oDist = 1867;
var result = value;
if (sca != 0) {
   var factor = oDist / sca;
   var dist = length(C,O);
   result = dist/factor;
   result = [result,result,result];
} else result = [0,0,0];
result;
```

**Source** — [Duik](https://rxlaboratorio.org/rx-tool/duik/) by RxLaboratory.
