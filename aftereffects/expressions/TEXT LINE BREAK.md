# Text Line Break

Apply to Source Text to turn each period followed by a space into a line break. Replace `Text from here` with the source layer name. Use `\r` or `\n` for line breaks.

```js
thisComp.layer("Text from here").text.sourceText.split(". ").join("\r");
```
