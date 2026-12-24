# Sine Wave and Wiggle

## Sine wave

Use this VEX expression on the right side of an assignment for regular oscillation. `freq` sets radians per frame and `amp` sets the peak value.

```c
sin(@Frame * ch("freq")) * ch("amp")
```

## Generate and read a noise wiggle

**1. Generate the value in VEX.** Name the Attribute Wrangle `wiggle_Z` and set **Run Over** to **Detail (only once)**. Use `amp` to control the strength and `freq` to control the speed.

```c
float t = @Time + 12345;  // or use @Frame if you prefer discrete steps
float amp = ch("amp");
float freq = ch("freq");
@wiggle_Z = amp * (noise(t * freq) - 0.5) * 2;
```

**2. Read the value in HScript.** Paste this expression into a parameter on a sibling node to drive it with the `wiggle_Z` detail attribute.

```text
detail("../wiggle_Z", "wiggle_Z", 0)
```
