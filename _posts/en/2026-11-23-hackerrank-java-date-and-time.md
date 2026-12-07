---
title: "[HackerRank] Java Date and Time"
date: 2026-11-23 14:00:00 +01:00
description: "Find the day of the week from a month, day and year. How to get a Calendar, MONTH starting at 0, DAY_OF_WEEK, and a LocalDate solution"
categories: [HackerRank, Java]
tags: [Java, Algorithm, HackerRank]
render_with_liquid: false
---

# Problem

[HackerRank - Java Date and Time](https://www.hackerrank.com/challenges/java-date-and-time/problem)

Complete `findDay(int month, int day, int year)`, which returns the day of the week for that date **in upper-case English**.

|Input|Output|
|---|---|
|`08 05 2015`|`WEDNESDAY`|

The `main` method that reads input and prints the result is already given. You only fill in `findDay`.

The `Calendar` class itself is covered in a separate post.

[[java-calendar]]

# Concepts to know first

## You can't create a Calendar with new

`Calendar` is an `abstract class`, so `new Calendar(...)` fails to compile with "Calendar is abstract; cannot be instantiated". It also has no public constructor taking `(int, int, int)`.

Get an object with `Calendar.getInstance()` and set the date with `set`, or create the concrete class `GregorianCalendar` directly.

```java
Calendar c = Calendar.getInstance();
c.set(year, month - 1, day);

// or
Calendar c2 = new GregorianCalendar(year, month - 1, day);
```

## MONTH starts at 0

Months in `Calendar` go from `0` (January) to `11` (December). If you pass the input `08` as is, it is treated as September. September 5, 2015 was a Saturday, so you'd get `SATURDAY`, which is wrong. Pass `month - 1` instead.

## Read the weekday with DAY_OF_WEEK

After setting the date, read the weekday with `get(Calendar.DAY_OF_WEEK)`. The value is a number from `1` (Sunday) to `7` (Saturday), so you need one more step to turn it into a name.

# Solution

## With Calendar

```java
public static String findDay(int month, int day, int year) {
    Calendar c = Calendar.getInstance();
    c.set(year, month - 1, day);   // MONTH starts at 0

    return c.getDisplayName(Calendar.DAY_OF_WEEK, Calendar.LONG, Locale.ENGLISH)
            .toUpperCase();        // "Wednesday" → "WEDNESDAY"
}
```

`getDisplayName` returns a name with only the first letter capitalized, like `"Wednesday"`, so add `toUpperCase()`.
Without a locale it uses the default locale of the machine, so an English name is not guaranteed. Pass `Locale.ENGLISH` explicitly.

Instead of `getDisplayName`, you can also map the number with an array. `DAY_OF_WEEK` starts at `1` (Sunday), so leave index 0 empty.

```java
String[] days = {"", "SUNDAY", "MONDAY", "TUESDAY", "WEDNESDAY", "THURSDAY", "FRIDAY", "SATURDAY"};
return days[c.get(Calendar.DAY_OF_WEEK)];
```

## With LocalDate

Since Java 8, `java.time.LocalDate` makes it shorter. Months start at 1, so there is no `month - 1`.

```java
import java.time.LocalDate;

public static String findDay(int month, int day, int year) {
    return LocalDate.of(year, month, day).getDayOfWeek().toString();
}
```

`getDayOfWeek()` returns a `DayOfWeek` enum, and an enum's `toString()` returns the constant name `"WEDNESDAY"`. It is already upper case, so no conversion is needed.

The problem template does not import `java.time`, so add `import java.time.LocalDate;` or use the full name like `java.time.LocalDate.of(...)`.

The `LocalDate` class is covered in a separate post.

[[java-localdate]]

|Item|`Calendar` solution|`LocalDate` solution|
|---|---|---|
|Creating the object|`Calendar.getInstance()` + `set`|`LocalDate.of(y, m, d)`|
|Month|`month - 1`|`month` as is|
|Weekday name|`getDisplayName(...)` + `toUpperCase()`|`getDayOfWeek().toString()`|
|What the problem intends|using `Calendar`|the more modern way|

The problem statement introduces the `Calendar` class, so use the `Calendar` solution for practice and the `LocalDate` solution in real code.

# Summary

- `Calendar` is abstract. `new Calendar(...)` does not compile; get one with `Calendar.getInstance()`.
- `MONTH` in `Calendar` starts at `0`, so pass the input month as `month - 1`.
- Read the weekday with `get(Calendar.DAY_OF_WEEK)` and get its name with `getDisplayName(..., Locale.ENGLISH)`.
- `LocalDate.of(year, month, day).getDayOfWeek().toString()` solves it in one line.

# Saying it out loud

> `Calendar` is an abstract class, so it cannot be created with `new`. I get an instance with `Calendar.getInstance()` and set the date with `set(year, month - 1, day)`, because months in `Calendar` start at 0.

> Then I read `DAY_OF_WEEK` and turn it into an English name with `getDisplayName` and `toUpperCase()`. With Java 8 or later, `LocalDate.of(year, month, day).getDayOfWeek().toString()` gives "WEDNESDAY" in one line.
