# Split Comp Offset

Reads the third part of a comp name such as `Show - Screen - 2` and returns a horizontal offset for 1920 px panels with 3 px gaps. Panel 2 gives −1923 px.

```js
-((((thisComp.name.split(" - ")[2])-1)*1920)+(((thisComp.name.split(" - ")[2])-1)*3))
```
