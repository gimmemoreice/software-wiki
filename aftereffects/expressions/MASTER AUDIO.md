# Master Audio

Converts the current comp time to the `Master` timeline by adding the matching precomp layer’s start time. The layer name must match the comp name. This assumes normal playback speed without time remapping. The result is a time in seconds and does not play audio by itself.

```js
MasterC = "Master";
PreC = thisComp.name;

C = comp(MasterC);
L = C.layer(PreC);
Main_T = time + L.startTime
```
