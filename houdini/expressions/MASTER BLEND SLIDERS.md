# Master Blend Sliders

## Slider 1

Create a `master_blend` parameter ranging from 0 to 1. Put each expression on its own slider. The first peaks at 0.2 and fades to zero at 0.4.

```text
max(0, min(ch("master_blend") / 0.2, 2 - ch("master_blend") / 0.2))
```

## Slider 2

Fades in at 0.2, peaks at 0.4 and fades out at 0.6.

```text
max(0, min((ch("master_blend") - 0.2) / 0.2, 2 - (ch("master_blend") - 0.2) / 0.2))
```

## Slider 3

Peaks at 0.6, halfway between the second and fourth peaks.

```text
max(0, min((ch("master_blend") - 0.4) / 0.2, 2 - (ch("master_blend") - 0.4) / 0.2))
```

## Slider 4

Peaks at 0.8 and fades out as the fifth slider takes over.

```text
max(0, min((ch("master_blend") - 0.6) / 0.2, 2 - (ch("master_blend") - 0.6) / 0.2))
```

## Slider 5

Rises from zero at 0.8 to full strength at 1 and holds there.

```text
max(0, min((ch("master_blend") - 0.8) / 0.2, 1))
```
