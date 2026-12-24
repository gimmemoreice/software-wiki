# Maximum Detail Value

Run once in a Detail Wrangle to store the largest float detail value in `maxVal`. The initial zero assumes non-negative values.

```c
// Initialize maxVal to 0 (assuming all attributes are non-negative)
float maxVal = 0;

// Retrieve a list of all detail attribute names from the input geometry
string attrs[] = detailintrinsic(0, "detailattributes");

// Loop through each attribute name in the list
foreach (string attr; attrs) {
    // Read the float value of the current detail attribute
    float val = detail(0, attr, 0);
    
    // Update maxVal if the current attribute value is greater
    maxVal = max(maxVal, val);
}

// Store the computed maximum value as a float detail attribute "maxVal"
f@maxVal = maxVal;
```
