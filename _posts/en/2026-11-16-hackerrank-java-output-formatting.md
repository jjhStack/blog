---
title: "[HackerRank] Java Output Formatting"
date: 2026-11-16 09:05:00 +01:00
description: "Use printf with %-15s and %03d to print a string left-aligned in 15 columns and an integer as 3 zero-padded digits"
categories: [HackerRank, Java]
tags: [Java, Algorithm, HackerRank]
render_with_liquid: false
---

# Problem

[HackerRank - Java Output Formatting](https://www.hackerrank.com/challenges/java-output-formatting/problem)

Each line has one string and one integer. Print them in two columns.

- First column: the string, **left-aligned in exactly 15 characters**. Fill the rest with spaces.
- Second column: the integer in **exactly 3 digits**. If it is shorter, pad the front with `0`.

Strings are at most 10 characters and integers are between 0 and 999, so a string never goes past 15 characters and an integer never goes past 3 digits.

Input

```
java 100
cpp 65
python 50
```

Output

```
================================
java           100
cpp            065
python         050
================================
```

The problem checks whether you know `printf` format specifiers. Their syntax is in a separate post.

[[java-string-formatting]]

# Solution

```java
import java.util.Scanner;

public class Solution {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);

        System.out.println("================================");
        for (int i = 0; i < 3; i++) {
            String s1 = sc.next();
            int x = sc.nextInt();
            System.out.printf("%-15s%03d%n", s1, x);
        }
        System.out.println("================================");
        sc.close();
    }
}
```

The loop count 3 comes with the HackerRank template. The input always has 3 lines.

# Taking the format string apart

`"%-15s%03d%n"` is three specifiers in a row.

|Specifier|Flag|Width|Conversion|Meaning|
|---|---|---|---|---|
|`%-15s`|`-` (left-justify)|15|`s` (string)|string left-aligned in 15 columns, spaces on the right|
|`%03d`|`0` (zero-pad)|3|`d` (decimal integer)|integer right-aligned in 3 columns, `0` in front|
|`%n`|-|-|`n` (line break)|the line break of the current OS|

If you run it, the part between `[` and `]` is exactly 18 columns (15 + 3).

```
[java           100]
[cpp            065]
[python         050]
```

## Right alignment is the default

With only a width, the value is **right-aligned**. To push a string to the left you need the `-` flag.

|Format|Result|
|---|---|
|`%10s`|`[      java]`|
|`%-10s`|`[java      ]`|

## The width is a minimum

Passing `1234` to `%03d` prints `1234` without cutting it. Width means "take at least this much", not "cut anything longer". The range here is 0 to 999, so it does not matter for this problem.

## `%n` and `\n`

Both are line breaks, but `%n` uses the line break of the running OS (`\r\n` on Windows, `\n` on Linux/Mac). With `printf`, `%n` is the convention.

# Summary

- `printf(format, values...)` fills each `%` specifier in the format string with the values, in order.
- `%-15s`: left-align the string in 15 columns. Without `-`, it is right-aligned.
- `%03d`: make the integer 3 columns wide, padding the front with `0`.
- The width is a minimum, so longer values are not cut.
- Use `%n` for line breaks.

# Saying it out loud

> I used `printf` with the format string `%-15s%03d%n`. The `%-15s` part left-justifies the string in a field of 15 characters, and `%03d` prints the integer in three digits, padding it with leading zeros.

> The width in a format specifier is a minimum width, so longer values are not cut off. That is fine here because the input strings are at most 10 characters and the integers are between 0 and 999.
