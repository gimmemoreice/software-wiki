# Master Blend Sliders

Create a `master_blend` parameter ranging from 0 to 1. Paste each expression into its corresponding slider. As the master increases, each of the first four sliders fades in, peaks and fades out while the next rises.

**Slider 1** — Peaks at 0.2 and returns to zero at 0.4.

```text
max(0, min(ch("master_blend") / 0.2, 2 - ch("master_blend") / 0.2))
```

**Slider 2** — Peaks at 0.4 and returns to zero at 0.6.

```text
max(0, min((ch("master_blend") - 0.2) / 0.2, 2 - (ch("master_blend") - 0.2) / 0.2))
```

**Slider 3** — Peaks at 0.6 and returns to zero at 0.8.

```text
max(0, min((ch("master_blend") - 0.4) / 0.2, 2 - (ch("master_blend") - 0.4) / 0.2))
```

**Slider 4** — Peaks at 0.8 and returns to zero at 1.

```text
max(0, min((ch("master_blend") - 0.6) / 0.2, 2 - (ch("master_blend") - 0.6) / 0.2))
```

**Slider 5** — Rises from zero at 0.8 to full strength at 1 and holds there.

```text
max(0, min((ch("master_blend") - 0.8) / 0.2, 1))
```
