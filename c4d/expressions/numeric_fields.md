# Numeric Fields

## Distribute by object

Select multiple objects and enter this in a numeric field. Replace `value` with the step size, such as 50 for 50-unit spacing. `num` is the object index.

```text
num * value
```

## Subtract from each value

Use `x` for each object’s current field value. Replace `value` with the amount to subtract.

```text
x - value
```

## Add a random offset

Adds a random amount to each existing value. Change 100 to adjust the range.

```text
x + rnd(100);
```
