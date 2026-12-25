# Generative Structures

[Plaited](#plaited) · [Cross-Linked and Woven I](#cross-linked-and-woven-i) · [Knitted](#knitted) · [Woven II](#woven-ii)

Create a Formula spline. Set the upper parameter limit to `tMax` and paste only the right side of each equation into its X, Y or Z field. Increase the sample count for smoother bends. Each formula draws a strand. The finished forms in the reference also use repeated or arranged strands.

![Reference showing plaited, cross-linked, knitted and woven structures above their individual strands](../images/c4d_formulas.jpg)

[Open the full-resolution chart](../images/c4d_formulas.jpg)

**Reference chart and formulas** by [Mat Niedoba](https://matniedoba.de).

## Plaited

Advances along X while Z oscillates twice as fast as Y, creating an over-under path.

```text
tMax = 2
x(t) = 100*t
y(t) = 34*sin(4*t)
z(t) = 13*sin(8*t)
```

## Cross-Linked and Woven I

Both examples use this flat strand. The reference shows two different arrangements of the same curve.

```text
tMax = 3
x(t) = 10.5*t+2*atan(sin(t*pi))
y(t) = 2*sin(t*pi)
z(t) = 0
```

## Knitted

A sine wave pulls the strand back along X as it travels up and down in Y, forming loops.

```text
tMax = 2
x(t) = 25*sin(2*t*pi)+50*t
y(t) = -70*cos(t*pi)
z(t) = 0
```

## Woven II

Wraps the strand around the Y axis with a changing radius. The `2*t` term lifts it as it turns.

```text
tMax = 8
x(t) = (100+4*atan(cos(3.6*t*pi)))*cos(t*pi/3.75)
y(t) = 2*t
z(t) = (100+4*atan(cos(3.6*t*pi)))*sin(t*pi/3.75)
```
