# Master Audio

Converts the current comp time to the `Master` timeline by adding the matching precomp layer’s start time. The layer name must match the comp name.

```js
MasterC = "Master";
PreC = thisComp.name;

C = comp(MasterC);
L = C.layer(PreC);
Main_T = time + L.startTime
```
