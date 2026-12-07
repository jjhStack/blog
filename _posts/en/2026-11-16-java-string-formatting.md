---
title: "[Java] Format specifiers in printf and String.format"
date: 2026-11-16 09:00:00 +01:00
description: "The %[index$][flags][width][.precision]conversion syntax, common conversions and flags, rounding, locale, and common exceptions"
categories: [Java]
tags: [Java]
render_with_liquid: false
---

`System.out.printf()` and `String.format()` fill the `%` slots in a **format string** with values.
Both follow the same rules (`java.util.Formatter`); one prints the result and the other returns it as a string.

```java
System.out.printf("%s is %d years old%n", "Alex", 20);       // prints right away
String s = String.format("%s is %d years old", "Alex", 20);  // returns a string
String t = "%s is %d years old".formatted("Alex", 20);       // since Java 15
```

All results in this post come from running the code on JDK 21. Results are wrapped in `[` `]` so you can count the columns.

# Format specifier syntax

```
%[index$][flags][width][.precision]conversion
```

|Part|Example|Meaning|
|---|---|---|
|index|`2$`|which argument to use (in order if omitted)|
|flags|`-`, `0`, `+`, `,`|shape: alignment, padding, sign|
|width|`10`|the **minimum** number of columns|
|precision|`.2`|digits after the decimal point for numbers, max characters for strings|
|conversion|`d`, `s`, `f`|what form to turn the value into (required)|

Only the conversion is required; everything else can be left out. `%-15s` is flag `-`, width `15`, conversion `s`.

# Conversion characters

|Conversion|For|Example|Result|
|---|---|---|---|
|`d`|integer (decimal)|`%d`, 42|`[42]`|
|`f`|floating point (decimal)|`%f`, 3.14159|`[3.141590]`|
|`e`|floating point (exponent)|`%e`, 12345.678|`[1.234568e+04]`|
|`s`|any value (as a string)|`%s`, "java"|`[java]`|
|`c`|character|`%c`, 'A'|`[A]`|
|`b`|boolean|`%b`, true|`[true]`|
|`x` / `X`|integer (hex)|`%x`, 255|`[ff]` / `[FF]`|
|`o`|integer (octal)|`%o`, 8|`[10]`|
|`n`|line break|`%n`|the line break of the current OS|
|`%`|the `%` character|`%%`|`[%]`|

Without a precision, `%f` prints **6 digits** after the decimal point.

# Width and alignment

With only a width, values are **right-aligned** by default.

|Format|Value|Result|
|---|---|---|
|`%5d`|42|`[   42]`|
|`%-5d`|42|`[42   ]`|
|`%10s`|"java"|`[      java]`|
|`%-10s`|"java"|`[java      ]`|
|`%5s`|"python123"|`[python123]`|

As the last row shows, a value longer than the width is **not cut off**. The width is a minimum.
To cut a string, use precision: `%.2s` with `"java"` gives `[ja]`.

# Flags

|Flag|Meaning|Example|Result|
|---|---|---|---|
|`-`|left-justify|`%-5d`, 42|`[42   ]`|
|`0`|pad with zeros (numbers only)|`%05d`, 42|`[00042]`|
|`+`|show the sign on positive numbers too|`%+d`, 42|`[+42]`|
|`,`|thousands separator|`%,d`, 1234567|`[1,234,567]`|
|space|one space before positive numbers|`% d`, 42|`[ 42]`|
|`(`|negative numbers in parentheses|`%(d`, -42|`[(42)]`|

`0` only matters together with a width. `1234` in `%03d` is wider than the width, so it stays `[1234]`.

# Floating point: precision and rounding

|Format|Value|Result|
|---|---|---|
|`%.2f`|3.14159|`[3.14]`|
|`%8.2f`|3.14159|`[    3.14]`|
|`%08.2f`|-3.14159|`[-0003.14]`|
|`%.0f`|2.5|`[3]`|
|`%.0f`|3.5|`[4]`|

- The 8 in `%8.2f` is the **total** width, including the decimal point and the decimals.
- With the `0` flag, zeros are added after the sign.
- With `%.0f`, 2.5 becomes 3. `printf` rounds half up (`HALF_UP`), not banker's rounding (2.5 → 2).

# Changing argument order

|Format|Arguments|Result|
|---|---|---|
|`%2$s %1$s`|"world", "hello"|`[hello world]`|
|`%s %<s`|"hi"|`[hi hi]`|

`n$` uses the n-th argument, and `<` reuses the argument of the previous specifier.

# Locale

The look of numbers (decimal point, thousands separator) follows the locale. If the default locale uses a comma as the decimal point, the result changes.

```java
String.format("%.2f", 3.14159);                  // "3.14" (en_US)
String.format(Locale.GERMANY, "%.2f", 3.14159);  // "3,14"
```

When the output must match exactly, as on a judging server, pass the locale yourself, like `String.format(Locale.US, ...)`. `Scanner.nextDouble()` has the same issue.

[[java-scanner]]

# Common exceptions

|Code|Exception|Why|
|---|---|---|
|`printf("%d", 3.14)`|`IllegalFormatConversionException`|`d` only takes integers|
|`printf("%f", 3)`|`IllegalFormatConversionException`|`f` only takes floating point; an `int` is not converted automatically|
|`printf("%d %d", 1)`|`MissingFormatArgumentException`|fewer arguments than specifiers|

On the other hand, `%s` takes any value. `printf("%s", 3.14)` prints `3.14`, because it uses the value's `toString()`.

If there are **more** arguments than specifiers, the extra ones are ignored without an exception.

# Summary

- A format specifier is `%[index$][flags][width][.precision]conversion`; only the conversion is required.
- `d` integer, `f` floating point, `s` string, `n` line break, `%%` the `%` character.
- With only a width, values are right-aligned. Use `-` to left-align and `0` to pad with zeros.
- The width is a minimum, so long values are not cut. To cut a string, use `%.ns`.
- `%.nf` rounds to n digits after the decimal point. The width counts everything, including the decimal point.
- A conversion that doesn't match the value's type throws `IllegalFormatConversionException`.
- Number formatting follows the locale, so pass `Locale.US` when the output format is fixed.

# Saying it out loud

> A format specifier has the form `%[argument_index$][flags][width][.precision]conversion`, and only the conversion is required. For example, `%-15s` left-justifies a string in a field of 15 characters.

> The width is a minimum width, so longer values are never truncated. For floating-point numbers, the precision sets the number of digits after the decimal point, and the value is rounded half up.
