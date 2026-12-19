# Words from a List

Cycles Source Text through one list entry per frame. The comp’s display start time offsets the first entry.

```js
days = ["Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday", "Sunday"];
tf =
  timeToFrames(
    (t = time + thisComp.displayStartTime),
    (fps = 1.0 / thisComp.frameDuration),
    (isDuration = false)
  ) % days.length;
days[tf];
```
