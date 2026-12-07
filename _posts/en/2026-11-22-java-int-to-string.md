---
title: "[Java] How to convert an int to a String"
date: 2026-11-22 10:30:00 +01:00
description: "The difference between String.valueOf, Integer.toString and adding an empty string, plus Integer.parseInt for the other direction"
categories: [Java]
tags: [Java]
render_with_liquid: false
---

There are three main ways to turn an `int` into a `String`. I wrote this down while solving the problem below.

[[hackerrank-java-int-to-string]]

# Three ways

```java
int n = 100;

String a = String.valueOf(n);   // "100"
String b = Integer.toString(n); // "100"
String c = "" + n;              // "100"
```

|Item|`String.valueOf(n)`|`Integer.toString(n)`|`"" + n`|
|---|---|---|---|
|Whose method|static method of `String`|static method of `Integer`|not a method, the `+` operator|
|Accepted types|many overloads: `int`, `long`, `double`, `char`, `Object`, ...|`int`|any type|
|Passing a `null` object|`valueOf(Object)` returns `"null"`|not applicable, it takes `int`|becomes `"null"`|
|Shows the intent|yes|yes|"convert to a string" is less obvious|

## String.valueOf(int)

`String.valueOf(int)` calls `Integer.toString(int)` internally, so for an `int` both give the same result.
`String.valueOf` is overloaded for each type, so you can convert a `double`, a `boolean` or any object with the same name.

## Integer.toString(int)

A static method of the `Integer` class. There is also a version that takes a radix.

```java
Integer.toString(255);     // "255"
Integer.toString(255, 2);  // "11111111"
Integer.toString(255, 16); // "ff"
```

## "" + n

If one side of `+` is a `String`, the other side is turned into a string and joined (string concatenation). It is short, but the code does not say that converting is the goal.

# The other way: String to int

```java
int x = Integer.parseInt("100");      // 100 (int)
Integer y = Integer.valueOf("100");   // 100 (Integer object)
Integer.parseInt("abc");              // NumberFormatException
```

`parseInt` throws a `NumberFormatException` when the string is not a number. It is an unchecked exception, so you are not forced to write `try-catch`.

# Summary

- `int` → `String`: `String.valueOf(n)`, `Integer.toString(n)`, `"" + n`.
- `String.valueOf(int)` calls `Integer.toString(int)` internally, so the result is the same.
- Use `String.valueOf` or `Integer.toString` to make the intent clear.
- `String` → `int`: `Integer.parseInt(s)`. A non-number throws `NumberFormatException`.

# Saying it out loud

> To convert an `int` to a `String` in Java, you can use `String.valueOf(n)`, `Integer.toString(n)`, or string concatenation like `"" + n`. For an `int`, `String.valueOf` simply calls `Integer.toString`, so the result is the same.

> To go the other way, use `Integer.parseInt(s)`. It throws a `NumberFormatException` if the string is not a valid number.
