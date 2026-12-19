# Maintain Scale When Parented

Apply to a parented layer’s Scale to cancel its immediate parent’s scaling per axis. Use matching dimensions and avoid zero parent scale.

```js
s = [];
ps = parent.transform.scale.value;
for (i = 0; i < ps.length; i++) {
  s[i] = (value[i] * 100) / ps[i];
}
s;
```
