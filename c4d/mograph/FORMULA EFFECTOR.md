# Formula Effector

## Alternate clones

Enter this in the Formula Effector’s Formula field. Even clone IDs get zero and odd IDs get one.

```text
mod(id;2)
```

## Every nth clone

Selects IDs 0, 4, 8 and so on. Change the divisor 4 to another positive integer to adjust the interval.

```text
if( mod(id;4) == 0; 1; 0)
```

## Every nth clone with falloff

Strength repeats every four clones as 1, 0.5, 0, 0.5. To change the spacing, replace 4 with the interval and 2 with half that interval.

```text
if( mod(id;4) == 0; 1; if( mod(id;4) < (2); 2-mod(id;4) ; mod(id;2) )/(2) )
```

## Random quarter turns

Set the effector rotation to 90° on the desired axis. The rounded random result supplies whole multiples of that rotation.

```text
round(rnd(4;5.66))
```
