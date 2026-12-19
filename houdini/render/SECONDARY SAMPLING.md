# Secondary Sampling

With Pixel Oracle set to **Variance**, use this in **Minimum Samples** to take the square root of the pixel sample count with a lower bound of 1. Replace the curly quotes with straight quotes before use.

```text
max(1, sqrt(ch(“samplesperpixel”)))
```
