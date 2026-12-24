# Loop Wiggle

Add sliders named `freq` and `amp`. Two time-shifted wiggles crossfade across the comp duration so the motion loops smoothly.

```js
freq = effect("freq")("Slider");
amp = effect("amp")("Slider");
loopTime = thisComp.duration;
t = time % loopTime;
wiggle1 = wiggle(freq, amp, 1, 0.5, t);
wiggle2 = wiggle(freq, amp, 1, 0.5, t - loopTime);
linear(t, 0, loopTime, wiggle1, wiggle2);
```
