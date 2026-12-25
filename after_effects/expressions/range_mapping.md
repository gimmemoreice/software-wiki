# Range Mapping

## Slider to output range

Maps the slider’s input range (0 to 100) to an output range of −100 to 100. At 50 the output is zero.

```js
input = effect("Slider Control")("Slider");
inputLow = 0;
inputHigh = 100;
outputLow = -100;
outputHigh = 100;

linear(input, inputLow, inputHigh, outputLow, outputHigh);
```

## Rotation to percentage

Reads Rotation on `Day and Night`. Positive turns rise to 100 at 180°, hold until the next full turn and then reset.

```js
r = thisComp.layer("Day and Night").transform.rotation;
linear(r % 360, 0, 180, 0, 100);
```
