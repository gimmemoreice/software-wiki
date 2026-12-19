# Stepped Wiggle for 3D Position

Offsets 3D Position in random steps. Enable accumulation on an axis to keep moving in one direction. Other axes jump around the original position within the `amp` slider range.

```js
minStep = 10;   
maxStep = 80;   
amp = effect("amp")("Slider");   // used if not cumulative
minInterval = 0.041;
maxInterval = 2.0;

accumulateX = false;
accumulateY = false;
accumulateZ = false; 

dirX = 1;  //
dirY = 1;
dirZ = 1;

// ---- Maths ----
t = 0;
k = 0;
maxK = 10000; // seguridad
while (t <= time && k < maxK){
  seedRandom(k + 1001, true);
  dt = random(minInterval, maxInterval);
  t += dt;
  k++;
}
last = k - 1; // índice del último evento ocurrido

// ---- OFFSETS by axis
// X
ox = 0;
if (accumulateX){
  for (i = 0; i <= last; i++){
    seedRandom(i + 2001, true);
    ox += random(minStep, maxStep) * dirX;
  }
} else {
  seedRandom(last + 3001, true);
  ox = random(-amp, amp);
}

// Y
oy = 0;
if (accumulateY){
  for (i = 0; i <= last; i++){
    seedRandom(i + 4001, true);
    oy += random(minStep, maxStep) * dirY;
  }
} else {
  seedRandom(last + 5001, true);
  oy = random(-amp, amp);
}

// Z
oz = 0;
if (accumulateZ){
  for (i = 0; i <= last; i++){
    seedRandom(i + 6001, true);
    oz += random(minStep, maxStep) * dirZ;
  }
} else {
  seedRandom(last + 7001, true);
  oz = random(-amp, amp);
}

// ---- RESULT
[value[0] + ox, value[1] + oy, value[2] + oz]
```
