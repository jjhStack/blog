---
title: "[Java] The LocalDate class"
date: 2026-11-23 14:45:00 +01:00
description: "How to create java.time.LocalDate, read values, do immutable date arithmetic, the DayOfWeek and Month enums, date differences, and formatting and parsing"
categories: [Java]
tags: [Java]
render_with_liquid: false
---

`java.time.LocalDate` represents **only a date (year-month-day), without a time or time zone**. It's part of the `java.time` package added in Java 8, an API that fixes the rough edges of the old `Calendar`.

`Calendar` is covered in a separate post.

[[java-calendar]]

# What LocalDate is like

- **It holds only a date.** No hours, minutes, seconds or time zone. It fits dates where "what time" doesn't matter: birthdays, anniversaries, deadlines.
- **It is immutable.** Methods that change the date don't modify the object; they return a new `LocalDate`.
- **It is thread-safe.** Since the value never changes, many threads can share the same object safely.
- **Months start at 1.** January is `1`, December is `12`.

# Creating one

`LocalDate` has no public constructor. Use static factory methods.

```java
import java.time.LocalDate;
import java.time.Month;

LocalDate today = LocalDate.now();                 // today (system time zone)
LocalDate d1 = LocalDate.of(2015, 8, 5);           // 2015-08-05
LocalDate d2 = LocalDate.of(2015, Month.AUGUST, 5); // also works with the Month enum
LocalDate d3 = LocalDate.parse("2015-08-05");      // ISO string (yyyy-MM-dd)
```

An impossible date throws an exception right when you create it. That's different from `Calendar`, which by default rolls the overflow into the next month and quietly makes a different date.

```java
LocalDate.of(2015, 2, 30);  // DateTimeException: Invalid date 'FEBRUARY 30'
LocalDate.of(2015, 13, 1);  // DateTimeException: month out of range (1 to 12)
```

# Reading values

```java
LocalDate d = LocalDate.of(2015, 8, 5);

d.getYear();        // 2015
d.getMonthValue();  // 8          (int)
d.getMonth();       // AUGUST     (Month enum)
d.getDayOfMonth();  // 5
d.getDayOfWeek();   // WEDNESDAY  (DayOfWeek enum)
d.getDayOfYear();   // 217        (day number within the year)
d.lengthOfMonth();  // 31         (days in that month)
d.isLeapYear();     // false
```

Instead of passing a field constant like `Calendar`'s `get(Calendar.YEAR)`, each value has its own named method.

# The DayOfWeek and Month enums

Weekdays and months come back as **enums**, not numbers.

|Item|`DayOfWeek`|`Month`|
|---|---|---|
|Constants|`MONDAY` to `SUNDAY`|`JANUARY` to `DECEMBER`|
|`getValue()`|`1` (Monday) to `7` (Sunday)|`1` (January) to `12` (December)|
|`toString()`|the constant name, like `"WEDNESDAY"`|the constant name, like `"AUGUST"`|

In `DayOfWeek`, **Monday is 1**. In `Calendar.DAY_OF_WEEK`, Sunday was 1, so be careful when mixing the two APIs.

An enum's `toString()` returns the constant name, so you get the upper-case English name directly. For other forms of the name, use `getDisplayName`.

```java
import java.time.DayOfWeek;
import java.time.format.TextStyle;
import java.util.Locale;

DayOfWeek dow = LocalDate.of(2015, 8, 5).getDayOfWeek();

dow.toString();                                   // "WEDNESDAY"
dow.getValue();                                   // 3
dow.getDisplayName(TextStyle.FULL, Locale.ENGLISH);  // "Wednesday"
dow.getDisplayName(TextStyle.SHORT, Locale.ENGLISH); // "Wed"
dow.getDisplayName(TextStyle.FULL, Locale.KOREAN);   // "수요일"
```

# Date arithmetic

Add and subtract with `plus...` and `minus...`. Crossing the end of a month updates the month and year for you.

```java
LocalDate d = LocalDate.of(2015, 12, 30);

d.plusDays(5);     // 2016-01-04
d.minusWeeks(1);   // 2015-12-23
d.plusMonths(2);   // 2016-02-29  (there's no February 30, so it uses the last day of the month)
d.plusYears(1);    // 2016-12-30
```

To change only one field, use `with...`.

```java
d.withDayOfMonth(1);  // 2015-12-01  (the 1st of that month)
d.withYear(2020);     // 2020-12-30
```

## If you don't keep the result, nothing happens

`LocalDate` is immutable, so `plusDays` does not change the original object. You have to assign the result.

```java
LocalDate d = LocalDate.of(2015, 8, 5);
d.plusDays(1);       // makes a new object and throws it away; d is still 2015-08-05
d = d.plusDays(1);   // d becomes 2015-08-06
```

`Calendar`'s `add` changed the object itself, so you didn't need to keep a result. That difference makes this a common mistake for people used to `Calendar`.

# Comparing and date differences

```java
import java.time.Period;
import java.time.temporal.ChronoUnit;

LocalDate a = LocalDate.of(2015, 8, 5);
LocalDate b = LocalDate.of(2016, 1, 4);

a.isBefore(b);   // true
a.isAfter(b);    // false
a.equals(LocalDate.of(2015, 8, 5)); // true. Compare with equals, not ==

ChronoUnit.DAYS.between(a, b);   // 152  (total days)
Period p = Period.between(a, b); // P4M30D (4 months 30 days)
p.getMonths();                   // 4
p.getDays();                     // 30
```

`ChronoUnit.DAYS.between` returns the **total number of days**; `Period.between` returns **the difference split into years, months and days**. `Period`'s `getDays()` is not the total days but the days left after the months.

# Formatting and parsing

`DateTimeFormatter` turns a date into a string of the format you want, or reads a string in that format.

```java
import java.time.format.DateTimeFormatter;

DateTimeFormatter f = DateTimeFormatter.ofPattern("MM dd yyyy");

LocalDate d = LocalDate.parse("08 05 2015", f); // 2015-08-05
String s = d.format(DateTimeFormatter.ofPattern("yyyy.MM.dd")); // "2015.08.05"
d.toString();                                    // "2015-08-05" (ISO format)
```

Pattern letters are case-sensitive. `MM` is the month, `mm` is minutes. `LocalDate` has no time, so formatting with a time pattern like `mm` throws an exception.

# Classes similar to LocalDate

|Class|What it holds|Example|
|---|---|---|
|`LocalDate`|date|`2015-08-05`|
|`LocalTime`|time|`14:30:00`|
|`LocalDateTime`|date + time|`2015-08-05T14:30:00`|
|`ZonedDateTime`|date + time + time zone|`2015-08-05T14:30+09:00[Asia/Seoul]`|

`Local` means "not tied to a particular time zone". The same `LocalDateTime` points to different moments in Seoul and in London. When you need one real moment in time, use `ZonedDateTime` or `Instant`.

# Compared with Calendar

|Item|`Calendar`|`LocalDate`|
|---|---|---|
|Package|`java.util`|`java.time` (Java 8+)|
|Creating|`Calendar.getInstance()` then `set`|`LocalDate.of(y, m, d)`|
|Month|`0` to `11`|`1` to `12`|
|Weekday|`int`, Sunday is `1`|`DayOfWeek` enum, Monday is `1`|
|Impossible date|rolls into the next month by default|`DateTimeException`|
|Date arithmetic|`add` changes the object itself|`plusDays` returns a new object|
|What it holds|date, time and time zone|date only|

A `Calendar` you get from existing code can be turned into a `LocalDate` by casting to `GregorianCalendar` and going through `toZonedDateTime()`.

```java
Calendar c = Calendar.getInstance();
LocalDate d = ((GregorianCalendar) c).toZonedDateTime().toLocalDate();
```

Solving the same problem (finding the weekday from a date) with `Calendar` and with `LocalDate` is in this post.

[[hackerrank-java-date-and-time]]

# Summary

- `LocalDate` represents only a date, without time or time zone. It's immutable and thread-safe.
- Create it with `LocalDate.of(y, m, d)`, `now()` or `parse(...)`. Months start at `1`.
- An impossible date throws `DateTimeException`.
- `getDayOfWeek()` returns a `DayOfWeek` enum whose `toString()` is the upper-case name, like `"WEDNESDAY"`. In `DayOfWeek`, Monday is `1`.
- Methods like `plusDays` return a new object, so keep the result.
- For differences, use `ChronoUnit.DAYS.between` for total days and `Period.between` for years, months and days.
- Convert to and from strings with `DateTimeFormatter`, and don't mix up `MM` (month) and `mm` (minutes).

# Saying it out loud

> `LocalDate` represents a date without a time or a time zone. You create it with factory methods like `LocalDate.of(2015, 8, 5)` or `LocalDate.now()`, and months start at 1, unlike `Calendar`.

> `LocalDate` is immutable, so methods like `plusDays` return a new object instead of changing the original one. `getDayOfWeek()` returns a `DayOfWeek` enum, and its `toString()` gives the name in capital letters, such as "WEDNESDAY".
