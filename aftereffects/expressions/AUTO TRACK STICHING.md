# Auto Track Stitching

Combines several tracked nulls into one continuous motion by aligning their positions and blending the handoffs. Apply to Position on a master null and list the trackers in playback order.

```js
// Your tracked NULL's names
var names = [
    "mytracked_null_01",
    "mytracked_null_02",
    "mytracked_null_03",
    "mytracked_null_04",
    "mytracked_null_05"
];

var props = [];
var first = [];
var last = [];
var offsets = [];
var blendStart = [];
var blendEnd = [];

var blendWidth = thisComp.frameDuration * 8;

// Read all tracker keyframe ranges
for (var i = 0; i < names.length; i++) {
    var lyr = thisComp.layer(names[i]);
    props[i] = lyr.transform.position;

    first[i] = props[i].key(1).time;
    last[i] = props[i].key(props[i].numKeys).time;
}

// First track has no offset
offsets[0] = props[0].valueAtTime(first[0])
           - props[0].valueAtTime(first[0]);

// Calculate offsets and transitions
for (var i = 1; i < names.length; i++) {

    var overlapStart = Math.max(first[i-1], first[i]);
    var overlapEnd = Math.min(last[i-1], last[i]);

    var handoff;

    if (overlapEnd > overlapStart) {
        handoff = (overlapStart + overlapEnd) / 2;

        var half = Math.min(
            blendWidth / 2,
            (overlapEnd - overlapStart) / 2
        );

        blendStart[i] = handoff - half;
        blendEnd[i] = handoff + half;

    } else {
        // Handle tracks without overlapping keyframes
        handoff = (last[i-1] + first[i]) / 2;

        blendStart[i] = handoff - blendWidth / 2;
        blendEnd[i] = handoff + blendWidth / 2;
    }

    // Match the new track to the previous one
    offsets[i] =
        props[i-1].valueAtTime(handoff)
        + offsets[i-1]
        - props[i].valueAtTime(handoff);
}

// Evaluate the stitched animation
var result = props[0].valueAtTime(time) + offsets[0];

for (var i = 1; i < names.length; i++) {

    if (time < blendStart[i]) {
        result = props[i-1].valueAtTime(time)
               + offsets[i-1];
        break;

    } else if (time <= blendEnd[i]) {

        var a = props[i-1].valueAtTime(time)
              + offsets[i-1];

        var b = props[i].valueAtTime(time)
              + offsets[i];

        var t = (time - blendStart[i]) /
                (blendEnd[i] - blendStart[i]);

        result = a + (b - a) * t;
        break;

    } else {
        result = props[i].valueAtTime(time)
               + offsets[i];
    }
}

result;

```
