# Looping Rotation

Paste into a rotation parameter to complete one turn over the render range. The extra frame in the denominator prevents a duplicate pose at the loop boundary.

```text
(($FF - $RFSTART) / ($RFEND - $RFSTART + 1)) * 360
```
