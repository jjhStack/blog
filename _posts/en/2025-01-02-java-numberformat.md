---
title: "[Java] Formatting numbers and currency with NumberFormat"
date: 2025-01-02 10:00:00 +01:00
description: "java.text.NumberFormat factory methods, currency formats that change with the Locale, making an Indian Locale, rounding mode, and why the output differs between Java versions"
categories: [Java]
tags: [Java, NumberFormat, Locale]
render_with_liquid: false
---

`java.text.NumberFormat` turns numbers into **strings that fit a country and language (Locale)**. The same `12324.134` is written `$12,324.13` in the US and `12 324,13 €` in France. The Locale decides the thousands separator, the decimal point and where the currency symbol goes, and `NumberFormat` prints by those rules.

[[https://docs.oracle.com/javase/8/docs/api/java/text/NumberFormat.html]]

# You don't create it with new

`NumberFormat` is an `abstract class`. `new NumberFormat()` is a compile error; you get an object from a **factory method**. The object you get back is usually its subclass `DecimalFormat`.

|Method|Use|Output for `1234.5` (`Locale.US`)|
|---|---|---|
|`getInstance()` / `getNumberInstance()`|plain numbers|`1,234.5`|
|`getIntegerInstance()`|integers (rounds the decimals)|`1,234`|
|`getCurrencyInstance()`|currency|`$1,234.50`|
|`getPercentInstance()`|percent (multiplies by 100)|`123,450%`|

Each method has a version that takes a Locale. Without one, it uses **the JVM's default Locale**, so the result can differ from machine to machine. When the output format is fixed, always pass the Locale.

```java
NumberFormat nf = NumberFormat.getCurrencyInstance(Locale.US);
String s = nf.format(12324.134);   // "$12,324.13"
```

# Locale

`java.util.Locale` is a **language + country** pair. Common pairs come as constants.

|Constant|language_country|
|---|---|
|`Locale.US`|`en_US`|
|`Locale.CHINA`|`zh_CN`|
|`Locale.FRANCE`|`fr_FR`|
|`Locale.KOREA`|`ko_KR`|
|`Locale.JAPAN`|`ja_JP`|

For a country without a constant, like India, make one yourself. The first argument is the language code (ISO 639), the second is the country code (ISO 3166).

```java
Locale india = new Locale("en", "IN");     // Java 8
Locale india2 = Locale.of("en", "IN");     // Java 19 and later
```

Since Java 19 the `Locale` constructors are deprecated and `Locale.of(...)` is recommended. They still compile, so on Java 8 just use the constructor.

`Locale.CHINA` and `Locale.CHINESE` are different. `CHINESE` has only a language (`zh`) and no country, so as a currency format it can't decide whose money it is. Use `CHINA`, which includes the country, for currency.

# Currency format

`getCurrencyInstance(locale)` applies the country's **currency symbol, symbol position, number of decimals and separators** all at once.

```java
double payment = 12324.134;

String us     = NumberFormat.getCurrencyInstance(Locale.US).format(payment);
String china  = NumberFormat.getCurrencyInstance(Locale.CHINA).format(payment);
String france = NumberFormat.getCurrencyInstance(Locale.FRANCE).format(payment);
```

|Locale|Thousands|Decimal point|Symbol position|
|---|---|---|---|
|`en_US`|`,`|`.`|before (`$12,324.13`)|
|`zh_CN`|`,`|`.`|before (`￥12,324.13`)|
|`fr_FR`|space|`,`|after (`12 324,13 €`)|
|`ko_KR`|`,`|`.`|before, no decimals (`₩12,324`)|

The Korean won has 0 decimal places, so the decimals disappear. The number of decimals is set by the **currency (`java.util.Currency`)**, not the Locale.

## The French space is not a normal space

The space in the French format is not a regular space (`U+0020`) but a **no-break space**. It looks the same on screen, but comparing with a string you typed, `"12 324,13 €".equals(...)`, can return `false`. Keep this in mind when you compare output as strings.

# The output differs between Java versions

Locale rules come from the **locale data** bundled in the JDK. Since Java 9 the default data changed from the JDK's own data (`COMPAT`) to the Unicode Consortium's **CLDR** (JEP 252). So the same code prints different symbols depending on the version.

|Locale|Java 8|Java 9 and later (CLDR)|
|---|---|---|
|`en_IN`|`Rs.12,324.13`|`₹12,324.13`|
|`zh_CN`|`￥12,324.13` (full-width `U+FFE5`)|`¥12,324.13` (half-width `U+00A5`)|
|`fr_FR`|`12 324,13 €` (`U+00A0`)|`12 324,13 €` (recent JDKs use `U+202F` as the group separator)|

HackerRank's sample output (`Rs.`, `￥`) is based on Java 8. On a recent JDK your output may not match the sample. In that case choose Java 8, or use the old data with the run option `-Djava.locale.providers=COMPAT`. Note that `COMPAT` was marked for removal in Java 21 and removed in Java 23.

# Rounding is HALF_EVEN

The default rounding mode of `NumberFormat` is `RoundingMode.HALF_EVEN` (banker's rounding). An exact half goes **to the even side**.

```java
NumberFormat nf = NumberFormat.getInstance(Locale.US);
nf.setMaximumFractionDigits(0);
nf.format(2.5);   // "2"  (even side)
nf.format(3.5);   // "4"
```

`12324.134` is not a half, so it simply becomes `12324.13`. To change rounding, use `setRoundingMode(RoundingMode.HALF_UP)`.

A double can't hold a value like `2.675` exactly and stores an approximation, so rounding sometimes gives an unexpected result. How a double stores real numbers is covered separately.

[[double-precision]]

# Common settings

|Method|What it does|
|---|---|
|`setMinimumFractionDigits(n)`|at least n decimal places (pads with 0)|
|`setMaximumFractionDigits(n)`|at most n decimal places (rounds the rest)|
|`setGroupingUsed(false)`|turns off the thousands separator|
|`setRoundingMode(mode)`|changes the rounding mode|
|`setCurrency(currency)`|changes the currency (symbol and decimal places change)|

```java
NumberFormat nf = NumberFormat.getInstance(Locale.US);
nf.setMinimumFractionDigits(2);
nf.setMaximumFractionDigits(2);
nf.format(3.1);      // "3.10"
nf.format(1234567);  // "1,234,567.00"
```

# String to number: parse

The opposite of `format` is `parse`. If the start of the string can't be read as a number, it throws the checked exception `ParseException`.

```java
NumberFormat nf = NumberFormat.getInstance(Locale.FRANCE);
Number n = nf.parse("1234,5");     // 1234.5 (in France the comma is the decimal point)
nf.parse("abc");                   // ParseException
```

`parse` reads as far as it can and drops the rest. So with a regular space, as in `"1 234,5"`, it reads only the `1` before the space.

# Compared with String.format

`String.format("%,.2f", x)` can also add thousands separators and fix the decimals. But you have to add the currency symbol and its position yourself. For country-specific currency formats use `NumberFormat`; for simple alignment `String.format` is easier.

[[java-string-formatting]]

# Warning: not thread-safe

`NumberFormat` (and `DecimalFormat`) changes internal state as it works, so **multiple threads must not share one instance**. Create one per thread or keep it in a `ThreadLocal`.

# Summary

- `NumberFormat` turns numbers into strings that fit a Locale. It's an `abstract class`, so get it from factory methods like `getInstance` and `getCurrencyInstance`.
- Without a Locale it uses the JVM default. When the output is fixed, always pass the Locale.
- India has no constant; create it with `new Locale("en", "IN")` (`Locale.of` on Java 19+).
- The currency format changes the symbol, its position, the separators and the decimals together. The French space is not a normal space.
- Since Java 9 the locale data is CLDR, so output changes, e.g. `Rs.` → `₹` and `￥` → `¥`.
- Default rounding is `HALF_EVEN`. It is not thread-safe.

# Saying it out loud

> NumberFormat formats numbers according to a Locale, so getCurrencyInstance(Locale.FRANCE) puts the euro sign after the number and uses a space as the grouping separator.

> India has no built-in Locale constant, so I create one with new Locale("en", "IN"), and I keep in mind that Java 9 and later use CLDR data, which prints the rupee sign instead of "Rs.".
