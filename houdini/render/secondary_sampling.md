# Secondary Sampling

With **Pixel Oracle** set to **Variance**, enter this expression in **Minimum Samples**. It returns the square root of `samplesperpixel` with a minimum of 1. For example, 64 samples per pixel gives a minimum of 8.

```text
max(1, sqrt(ch("samplesperpixel")))
```
