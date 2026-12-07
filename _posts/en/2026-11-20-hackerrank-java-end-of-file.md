---
title: "[HackerRank] End-of-file"
date: 2026-11-20 09:35:00 +01:00
description: "Read input of unknown length until EOF and print each line with a line number. What I learned from getting it wrong twice"
categories: [HackerRank, Java]
tags: [Java, Algorithm, HackerRank]
render_with_liquid: false
---

# Problem

[HackerRank - Java End-of-file](https://www.hackerrank.com/challenges/java-end-of-file/problem)

Read input with an unknown number of lines until **EOF (End Of File)**, meaning there is no more data, and print each line with its line number and one space in front.
Every line is a non-empty string.

Input

```
Hello world
I am a file
Read me until end-of-file.
```

Output

```
1 Hello world
2 I am a file
3 Read me until end-of-file.
```

Input is read with `Scanner`. The EOF concept and the Scanner methods are covered below.

[[https://en.wikipedia.org/wiki/End-of-file]]

[[java-scanner]]

# First try

```java
Scanner sc = new Scanner(System.in);
String txt = sc.nextLine();
for (int i = 0; i < args.length; i++) {
    System.out.println(txt);
    txt = sc.nextLine();
}
```

Nothing was printed.

## Cause 1. args is not the number of input lines

`args` holds the **command-line arguments**: values you pass when you start the program.

```bash
java Solution hello world   # args = ["hello", "world"]
java Solution               # args = [] → args.length == 0
```

It has nothing to do with input coming in through stdin. HackerRank runs the program without arguments, so `args.length` is 0 and the loop never runs.

- `args`: values given when the program starts
- `System.in`: a stream of data flowing in while it runs

## Cause 2. Unknown count means while, not for

Since the number of lines is unknown, you need `while`, which loops while a condition is true, not `for`, which loops a fixed number of times.
The condition is `hasNextLine()`. It returns `true` if there is a line left to read and `false` at EOF.

# Second try

```java
Scanner sc = new Scanner(System.in);
String txt = sc.nextLine();
int i = 1;
while (sc.hasNextLine()) {
    System.out.printf("%d %s%n", i, txt);
    txt = sc.nextLine();
    i++;
}
```

This time there was output, but **the last line was missing.**

```
1 Hello world
2 I am a file
```

## Cause. The line being checked and the line being printed were out of step

Tracing the loop by hand makes it obvious.

|Moment|txt|hasNextLine()|Output|
|---|---|---|---|
|before the loop|"Hello world"|-|-|
|pass 1|"Hello world" → "I am a file"|true|1 Hello world|
|pass 2|"I am a file" → "Read me until..."|true|2 I am a file|
|pass 3 check|"Read me until..."|**false**|loop ends|

The third line is already in `txt`, but there is no line after it, so `hasNextLine()` returns `false` and the loop ends without printing it.

`hasNextLine()` asks **whether there is a line still to read**. This code uses that answer to decide **whether to print a line it already read**. What it checks and what it processes are one line apart: an **off-by-one error**.

There is a hidden problem too. If the input is completely empty, `sc.nextLine()` before the loop throws `NoSuchElementException` right away, because it reads without checking.

# Fix

Move the read into the loop so that **check → read → process** happens in a single pass.

```java
import java.util.Scanner;

public class Solution {
    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        int lineNumber = 1;

        while (sc.hasNextLine()) {          // 1. check
            String line = sc.nextLine();    // 2. read
            System.out.printf("%d %s%n", lineNumber, line); // 3. process
            lineNumber++;
        }

        sc.close();
    }
}
```

The line it checks is always the line it prints, and with empty input it never enters the loop, so it is safe.

# Summary

- `args` holds command-line arguments. Standard input is read from `System.in`.
- When the number of input lines is unknown, read until EOF with `while` and `hasNextLine()`.
- `hasNextLine()` checks **the next thing to read**. Put the check right next to the read, and don't read ahead outside the loop.
- Tracing **the first and last pass** of a loop by hand makes off-by-one bugs easy to catch.
- When testing by hand, send EOF with <kbd>Ctrl</kbd> + <kbd>D</kbd> on Mac/Linux, or <kbd>Ctrl</kbd> + <kbd>Z</kbd> then <kbd>Enter</kbd> on Windows.

# Saying it out loud

> Since the number of input lines is unknown, I used a while loop with `hasNextLine()` as the condition, so the program stops reading when it reaches EOF.

> I traced the loop manually and found an off-by-one error: the last line was read but never printed, because the condition checked for the next line instead of the current one.
