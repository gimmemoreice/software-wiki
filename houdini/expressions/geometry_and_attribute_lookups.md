# Geometry and Attribute Lookups

## Get the primitive count

Returns the primitive count of the sibling SOP named `OUT_node`. Replace the name with your target SOP.

```text
nprims("../OUT_node")
```

## Read a detail attribute

Reads component 0 of a detail attribute in an HScript parameter. Replace `../path_to_node` with the SOP path and `attname` with the attribute name.

```text
detail("../path_to_node", "attname", 0)
```

## Get a point position

Reads the X coordinate of point 0. The second argument selects the point. Set the last argument to 1 for Y or 2 for Z.

```text
point("../path_to_node", 0, "P", 0)
```
