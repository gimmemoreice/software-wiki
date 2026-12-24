# Formula Effector

## Alternate clones

Enter this in the Formula Effector’s Formula field. Even clone IDs get zero and odd IDs get one.

```text
mod(id;2)
```

## Every nth clone

Use a positive integer interval. For a fixed interval of four clones, replace every occurrence of `f` in the formula with 4. With 4, IDs 0, 4, 8 and so on receive full strength.

```text
if( mod(id;f) == 0; 1; 0)
```

## Every nth clone with falloff

For an even interval such as 4, strength tapers from each peak toward the midpoint and rises toward the next peak.

```text
if( mod(id;f) == 0; 1; if( mod(id;f) < (f/2); f/2-mod(id;f) ; mod(id;f/2) )/(f/2) )
```

## Random quarter turns

Set the effector rotation to 90° on the desired axis. The rounded random result supplies whole multiples of that rotation.

```text
round(rnd(4;5.66))
```
