---
title: "[CS] What is double-precision floating point"
date: 2025-01-01 10:00:00 +01:00
description: "How a double splits 64 bits into sign, exponent and fraction, what 15 to 17 significant digits means, why 0.1 + 0.2 is not 0.3, special values, and pitfalls in Java"
categories: [CS]
tags: [Java]
render_with_liquid: false
---

The **double-precision floating-point format** is a way to store a real number in **64 bits**. The international standard **IEEE 754** calls it **binary64**. `double` in Java and C, and `number` in JavaScript, all use this format.

[[https://en.wikipedia.org/wiki/Double-precision_floating-point_format]]

# What is floating point

**Floating point** means the decimal point "floats". A number is stored as **significand × base^exponent**, and changing the exponent moves the point. It's the same idea as scientific notation.

```
  123.45   = 1.2345 × 10^2
  0.000123 = 1.23   × 10^-4
```

Computers use base **2**, not 10. That lets the same 64 bits hold very large numbers (about 10^308) down to very small ones (about 10^-308). In exchange, **the number of significant digits is fixed**, so not every real number can be stored exactly.

# Why it's called "double"

It uses **twice the bits** of **single precision** (`float`), which uses 32. More bits mean both a wider range and more precision.

|Item|single (`float`)|double (`double`)|
|---|---|---|
|Total bits|32|64|
|Sign|1|1|
|Exponent|8|11|
|Fraction|23|52|
|Decimal significant digits|about 6 to 9|about 15 to 17|
|Largest value|about 3.4 × 10^38|about 1.8 × 10^308|

# How the 64 bits are split

```
 63  62 ........ 52  51 .............................. 0
[sign][ exponent 11 bits ][        fraction 52 bits        ]
  s         e                        f
```

- **Sign, 1 bit**: 0 is positive, 1 is negative.
- **Exponent, 11 bits**: how many times to multiply by 2. To also hold negative exponents, it stores the real exponent plus **1023 (the bias)**.
- **Fraction (mantissa), 52 bits**: the fractional part of the significand.

For ordinary numbers the value is:

```
value = (-1)^s × 1.f (binary) × 2^(e - 1023)
```

The leading `1.` is always 1, so it is not stored (the **hidden bit**). Only 52 bits are stored, but the real precision is **53 bits**.

## What 15 to 17 significant digits means

53 bits of precision is about 15.95 decimal digits. Remember it as two facts.

- A decimal number with up to **15 digits** comes back unchanged after you put it into a double and take it out.
- To write one double so it can't be confused with any other double, you need **17 digits**.

# Why 0.1 + 0.2 is not 0.3

```java
System.out.println(0.1 + 0.2);         // 0.30000000000000004
System.out.println(0.1 + 0.2 == 0.3);  // false
```

Decimal 0.1 repeats forever in binary.

```
0.1 (decimal) = 0.0001100110011001100110011... (binary, 0011 repeating)
```

It is cut and rounded at 52 bits, so the double holds not 0.1 but **the binary fraction closest to 0.1**. `BigDecimal` shows the value actually stored.

```java
System.out.println(new BigDecimal(0.1));
// 0.1000000000000000055511151231257827021181583404541015625
```

0.1 and 0.2 are each slightly off, and adding them makes the error visible. It's not a bug; binary floating point simply works this way.

# Special values

When the exponent bits are all 0 or all 1, the value has a special meaning.

|Value|How to get it|Description|
|---|---|---|
|`+0.0`, `-0.0`|`-1.0 * 0`|zero has a sign too. `0.0 == -0.0` is `true`|
|`Infinity`|`1.0 / 0`|the result of overflow or dividing by 0. No exception|
|`NaN`|`0.0 / 0`|Not a Number: an undefined result|
|subnormal|very small numbers|fills the space near 0 densely, without the hidden bit|

`NaN` is not even equal to itself. So check it with `Double.isNaN()`, not `==`.

```java
double x = 0.0 / 0;
System.out.println(x == x);           // false
System.out.println(Double.isNaN(x));  // true
```

Integer division `1 / 0` throws `ArithmeticException`, but floating-point division `1.0 / 0` gives `Infinity`.

# Pitfalls in Java

## Floating-point literals are double by default

`3.14` is a `double`. Add `f` to make it a `float`.

```java
double d = 3.14;
float f = 3.14f;   // without f it's a compile error (double → float loses precision)
```

Output formats like `%f` are covered separately.

[[java-string-formatting]]

## Double.MIN_VALUE is not the smallest negative number

|Constant|Value|Meaning|
|---|---|---|
|`Double.MAX_VALUE`|about 1.8 × 10^308|the largest positive number|
|`Double.MIN_NORMAL`|about 2.2 × 10^-308|the smallest **normal** positive number|
|`Double.MIN_VALUE`|about 4.9 × 10^-324|the smallest positive number **greater than 0** (subnormal)|

The smallest negative number is `-Double.MAX_VALUE`. The name confuses people often.

## Integers are exact only up to 2^53

With 53 bits of precision, integers above 2^53 (9,007,199,254,740,992) are stored with gaps.

```java
double big = 9007199254740992.0;      // 2^53
System.out.println(big + 1 == big);   // true: adding 1 changes nothing
```

That's also why JavaScript's `Number.MAX_SAFE_INTEGER` is 2^53 - 1. Handle large IDs and amounts with `long`.

## Compare with a tolerance

```java
double a = 0.1 + 0.2;
System.out.println(Math.abs(a - 0.3) < 1e-9);   // true
```

## Use BigDecimal for money

For amounts where no error is acceptable, use `BigDecimal`, and **create it from a string**. `new BigDecimal(0.1)` takes the already-off double value as is.

```java
new BigDecimal("0.1").add(new BigDecimal("0.2"));   // 0.3
new BigDecimal(0.1);                                 // 0.10000000000000000555...
BigDecimal.valueOf(0.1);                             // 0.1 (goes through Double.toString)
```

# Summary

- Double precision is the IEEE 754 **binary64** format. It splits 64 bits into **1 sign + 11 exponent + 52 fraction**.
- Thanks to the hidden bit, the precision is **53 bits**, about **15 to 17** decimal digits.
- The range is wide, about ±1.8 × 10^308, but numbers that don't end in binary, like 0.1, are stored as **approximations**.
- That's why `0.1 + 0.2 != 0.3`. Compare floating-point numbers with a tolerance instead of `==`.
- There are special values like `Infinity`, `NaN` and `-0.0`. Check `NaN` with `Double.isNaN()`.
- `Double.MIN_VALUE` is the smallest **positive** number. Integers are exact only up to 2^53.
- For money, use `BigDecimal("a string")`.

# Saying it out loud

> A double is a 64-bit IEEE 754 floating-point number: one sign bit, eleven exponent bits, and fifty-two fraction bits, which gives about 15 to 17 significant decimal digits.

> Since 0.1 cannot be represented exactly in binary, 0.1 + 0.2 is not exactly 0.3, so I compare doubles with a small tolerance and use BigDecimal for money.
