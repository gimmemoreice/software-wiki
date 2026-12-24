# Stepped Wiggle

Jumps between random values at irregular intervals and holds each value until the next jump. Add an `amp` slider to set the range from `-amp` to `amp`.

```js
amp = effect("amp")("Slider");
minInterval = 0.042;
maxInterval = 1.0;

t = 0;
k = 0;
while (t <= time){
	seedRandom(k+1, true);
	t += random(minInterval, maxInterval);
	k++;
}

seedRandom(k, true);
random(-amp, amp);
```
