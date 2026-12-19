# Geometry and Attribute Lookups

## Primitive count

Returns the number of primitives at the referenced SOP. Replace the curly quotes with straight quotes in Houdini.

```text
nprims(“../OUT_node”)
```

## Detail attribute

Reads component 0 of a detail attribute in an HScript parameter. Replace the example path, including its stray space, and `attname`.

```text
detail("../path_ to_node", "attname", 0)
```

## Point position

Reads the X coordinate of a point. Supply the point number and use component 1 or 2 for Y or Z.

```text
point("../path_to_node", point_number, "P", 0)
```
