# Node Names and Strings

## Get the parent node name

Returns the name of the container one level above the current node. Use it to build labels or output paths.

```text
opname("..")
```

## Remove a suffix

Removes every occurrence of `_beauty` from the current node name. For example, `car_beauty` becomes `car`.

```text
strreplace($OS, "_beauty", "")
```

## Remove multiple strings

Strips both `plate_` and `other_` in one expression by passing the first replacement into the second.

```text
strreplace(strreplace($OS, "plate_", ""), "other_", "")
```
