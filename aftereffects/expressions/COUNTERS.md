# Counters

## Modulo counter

Use on Source Text to repeat 1 through 30. Change the divisor to adjust the cycle length.

```js
(timeToFrames(
  (t = time + thisComp.displayStartTime),
  (fps = 1.0 / thisComp.frameDuration),
  (isDuration = false)
) %
  30) +
  1;
```

## Universal counter

Formats a Slider Control value with optional decimals, thousands separators and a dollar sign. For an animated count, set distinct start and end values and a positive `dur` in seconds. The supplied defaults read the same slider twice.

```js
numDecimals = 2;
commas = true;
dollarSign = true;
beginCount = effect("Slider Control")("Slider");
endCount = effect("Slider Control")("Slider");
dur = 0;

t = time - inPoint;
s = linear(t, 0, dur, beginCount, endCount).toFixed(numDecimals);

prefix = "";
if (s[0] == "-") {
  prefix = "-";
  s = s.substr(1);
}
if (dollarSign) prefix += "$";

if (commas) {
  decimals = "";
  if (numDecimals > 0) {
    decimals = s.substr(-(numDecimals + 1));
    s = s.substr(0, s.length - (numDecimals + 1));
  }
  outStr = s.substr(-s.length, ((s.length - 1) % 3) + 1);
  for (i = Math.floor((s.length - 1) / 3); i > 0; i--) {
    outStr += "," + s.substr(-i * 3, 3);
  }
  prefix + outStr + decimals;
} else {
  prefix + s;
}
```
