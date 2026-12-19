# Sine Wave and Wiggle

## Sine wave

Use this VEX expression on the right side of an assignment for regular oscillation. `freq` sets radians per frame and `amp` sets the peak value.

```c
sin(@Frame * ch("freq")) * ch("amp")
```

## Noise wiggle

Run once in a Detail Wrangle named `wiggle_Z` to generate a smoothly varying value. Adjust `amp` for strength and `freq` for speed.

```c
float t = @Time + 12345;  // or use @Frame if you prefer discrete steps
float amp = ch("amp");
float freq = ch("freq");
@wiggle_Z = amp * (noise(t * freq) - 0.5) * 2;
```

## Read the wiggle

Use this HScript expression in a parameter on a sibling node to drive it with the detail value.

```text
detail("../wiggle_Z", "wiggle_Z", 0)
```
