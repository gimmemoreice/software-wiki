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

Apply to Source Text and add a Slider Control to the same layer. Set it to the target amount. The count starts at zero at the layer’s in point and reaches the target after two seconds. Adjust `dur`, decimal places, commas and the dollar sign as needed.

```js
numDecimals = 2;
commas = true;
dollarSign = true;
beginCount = 0;
endCount = effect("Slider Control")("Slider").value;
dur = 2;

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
