---
title: "[Java] The Calendar class"
date: 2026-11-23 14:30:00 +01:00
description: "Why the abstract Calendar is created with getInstance(), MONTH starting at 0, finding the weekday with DAY_OF_WEEK, and how it compares with java.time's LocalDate"
categories: [Java]
tags: [Java]
render_with_liquid: false
---

`java.util.Calendar` converts between **a point in time (instant)** and **calendar fields** like year, month, day and hour. You put in a date and read out the weekday, or add a few days to a date.
I wrote this down while solving the problem below.

[[hackerrank-java-date-and-time]]

# Calendar is an abstract class

`Calendar` is an `abstract class`, so you can't create one with `new`.

```java
Calendar c = new Calendar(2015, 8, 5); // compile error: Calendar is abstract; cannot be instantiated
```

An abstract class defines only shared behavior and leaves the actual calculation to subclasses, because calendar rules (which years are leap years, when a year starts) differ between calendar systems. The main subclass Java provides is `GregorianCalendar`, the calendar most of the world uses.

There are two ways to get an object.

```java
// (1) factory method: returns a Calendar for the default locale and time zone
Calendar c1 = Calendar.getInstance();

// (2) create a subclass directly
Calendar c2 = new GregorianCalendar(2015, Calendar.AUGUST, 5);
```

`Calendar.getInstance()` returns an object filled with **the current date and time**. In most locales the actual type is `GregorianCalendar`.

# Field constants

`Calendar` identifies each part of a date with an integer constant. Read with `get(field)` and change with `set(field, value)`.

|Field|Meaning|Range|
|---|---|---|
|`YEAR`|year|e.g. `2015`|
|`MONTH`|month|**`0` (January) to `11` (December)**|
|`DAY_OF_MONTH`|day of the month|`1` to `31`|
|`DAY_OF_WEEK`|weekday|`1` (Sunday) to `7` (Saturday)|
|`HOUR_OF_DAY`|hour (24-hour clock)|`0` to `23`|
|`HOUR`|hour (12-hour clock)|`0` to `11`|
|`MINUTE`, `SECOND`|minute, second|`0` to `59`|

```java
Calendar c = Calendar.getInstance();
int year = c.get(Calendar.YEAR);
c.set(Calendar.DAY_OF_MONTH, 1);
```

## MONTH starts at 0

This is the most common mistake with `Calendar`. January is `0`, August is `7`, December is `11`.

```java
Calendar c = Calendar.getInstance();
c.set(2015, 8, 5);      // becomes September 5, 2015
c.set(2015, 8 - 1, 5);  // August 5, 2015
c.set(2015, Calendar.AUGUST, 5); // the constant avoids confusion (AUGUST == 7)
```

If the input uses human months (1 to 12), pass `month - 1`.

## DAY_OF_WEEK starts with Sunday as 1

`Calendar.SUNDAY` is `1`, `MONDAY` is `2`, ..., `SATURDAY` is `7`. It neither starts at 0 nor starts on Monday.

# Getting the weekday name

`DAY_OF_WEEK` is a number, so you need a way to turn it into a name.

```java
Calendar c = Calendar.getInstance();
c.set(2015, Calendar.AUGUST, 5);

int dow = c.get(Calendar.DAY_OF_WEEK); // 4 (WEDNESDAY)

// (1) getDisplayName: the name for a locale
String name = c.getDisplayName(Calendar.DAY_OF_WEEK, Calendar.LONG, Locale.ENGLISH); // "Wednesday"

// (2) map it with an array: leave index 0 empty
String[] days = {"", "SUNDAY", "MONDAY", "TUESDAY", "WEDNESDAY", "THURSDAY", "FRIDAY", "SATURDAY"};
String name2 = days[dow]; // "WEDNESDAY"
```

If you call `getDisplayName` without a locale, it uses the default locale, so on a Korean system you may get `"수요일"`. Pass `Locale.ENGLISH` when you need the English name.

# Date arithmetic: add and roll

```java
Calendar c = Calendar.getInstance();
c.set(2015, Calendar.DECEMBER, 30);
c.add(Calendar.DAY_OF_MONTH, 5);  // January 4, 2016 (month and year move up too)

c.set(2015, Calendar.DECEMBER, 30);
c.roll(Calendar.DAY_OF_MONTH, 5); // December 4, 2015 (only the day wraps; the month stays)
```

`add` carries the overflow into the larger fields; `roll` only wraps within that one field.

# Calendar's drawbacks and java.time

`Calendar` is an old API with many rough edges.

- Months start at 0, which invites mistakes.
- Objects are **mutable**. `set` and `add` change the object itself, so sharing one object across places gets messy.
- It is not thread-safe.

That's why Java 8 added the `java.time` package (`LocalDate`, `LocalDateTime`, `DayOfWeek` and others). New code usually uses `java.time`.

```java
import java.time.LocalDate;

LocalDate date = LocalDate.of(2015, 8, 5);   // months start at 1
String name = date.getDayOfWeek().toString(); // "WEDNESDAY"
LocalDate next = date.plusDays(5);            // returns a new object; date is unchanged
```

|Item|`Calendar`|`LocalDate`|
|---|---|---|
|Package|`java.util`|`java.time` (Java 8+)|
|Creating|`Calendar.getInstance()` then `set`|`LocalDate.of(y, m, d)`|
|Month|`0` to `11`|`1` to `12`|
|Weekday|`int` (`1` = Sunday)|`DayOfWeek` enum (`MONDAY` to `SUNDAY`)|
|Changing|the object itself changes (mutable)|returns a new object (immutable)|
|What it holds|date, time and time zone|date only|

How to use `LocalDate` is covered in a separate post.

[[java-localdate]]

# Summary

- `Calendar` is abstract, so `new Calendar(...)` does not compile. Create one with `Calendar.getInstance()` or `new GregorianCalendar(...)`.
- `getInstance()` returns an object set to the current date and time. Put in the date you want with `set`.
- `MONTH` starts at `0`. Pass human months as `month - 1`.
- `DAY_OF_WEEK` runs from `1` (Sunday) to `7` (Saturday).
- Get weekday names with `getDisplayName(..., Locale.ENGLISH)` or an array.
- New code mostly uses `java.time.LocalDate`, where months start at 1 and objects are immutable.

# Saying it out loud

> `Calendar` is an abstract class, so you cannot create it with `new`. You get an instance with `Calendar.getInstance()`, which usually returns a `GregorianCalendar` set to the current date and time, and then you set the fields you need.

> Be careful with the fields: `MONTH` starts at 0 for January, and `DAY_OF_WEEK` goes from 1 for Sunday to 7 for Saturday. Since Java 8, the `java.time` API, such as `LocalDate`, is usually a better choice because months start at 1 and the objects are immutable.
