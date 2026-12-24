# Get Current Date

Formats the system date as `YYYY/MM/DD` for Source Text. Change `divider` for a different separator or set `yearLength` to 2 for a short year.

```js
d = new Date(Date(0));

// Format Settings
divider = "/"
yearLength = 4; // use 2 for YY, 4 for YYYY

function padZeros(n){
  if(n <= 9){
    return "0" + n;
  }
  return n
}
yearTrim = (yearLength===2) ? 2 : 0;
"" + d.getFullYear().toString().substring(yearTrim,4) + divider + padZeros(d.getMonth()+1) + divider + padZeros(d.getDate());
```
