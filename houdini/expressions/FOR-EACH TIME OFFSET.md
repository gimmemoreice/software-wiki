# For-Each Time Offset

Inside a For-Each loop, connect the metadata node to Spare Input 0 on a Time Shift SOP. Set Frame to this expression. Each iteration samples 15 frames later, with `-1` referring to the spare input.

```text
$F + detail(-1, 'iteration', 0) * 15
```
