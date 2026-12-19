# Keep Stroke Width

Compensates Stroke Width for the layer’s X scale and its parents’ X scales. It also accounts for camera distance and zoom when available.

```js
try{
    s = scale[0]/100;
    L = thisLayer;
    w = value;
    if( s != 0){
        while (L.hasParent){
        s *= L.parent.scale[0]/100;
        L = L.parent;
        }
        try{
            var aciveCam = thisComp.activeCamera;
            var distands = length ( aciveCam.toWorld([0,0,0]) , toWorld(anchorPoint) );
            w *= ( distands/aciveCam.zoom )
        }catch(e){
            w=w
        };
        w/s
    }
}catch(e){value};
```
