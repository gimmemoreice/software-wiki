# DaVinci Resolve (Fusion)

## Cinema 4D motion vector channel

In a Custom Tool channel expression, subtract 0.5 from values of `c1` above 0.5 and return zero otherwise. This discards the negative half of a centered vector channel. Use it only when you want the positive component.

```text
if (c1 > 0.5, c1 - 0.5, c1-c1)
```

## Posterize time

Use on a frame-based source time control to hold each sampled frame for 12 frames. Frames 0 through 11 sample frame 0, frames 12 through 23 sample frame 12, and so on.

```text
floor(time/12)*12
```
