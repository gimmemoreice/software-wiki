Fix C4D Motion Vector pass:
`if (c1 > 0.5, c1 - 0.5, c1-c1)`

Posterize time:
`floor(time/12)*12`