---
title: "[HackerRank] Java Int to String"
date: 2026-11-22 10:00:00 +01:00
description: "A problem about turning an int into a String. The compile errors and the missed intent of my answer that just printed Good job, and solving it again with String.valueOf"
categories: [HackerRank, Java]
tags: [Java, Algorithm, HackerRank]
render_with_liquid: false
---

# Problem

[HackerRank - Java Int to String](https://www.hackerrank.com/challenges/java-int-to-string/problem)

Read an integer `n` and turn it into a string. If the converted string is correct, `Good job` is printed; otherwise `Wrong answer`.

|Input|Output|
|---|---|
|`100`|`Good job`|

The editor started with only an empty `main`. Input, conversion and output all had to be written by hand.

```java
import java.io.*;
import java.util.*;

public class Solution {

    public static void main(String[] args) {
        /* Enter your code here. Read input from STDIN. Print output to STDOUT. Your class should be named Solution. */
    }
}
```

# My solution

```java
import java.io.*;
import java.util.*;

public class Solution {

    public static void main(String[] args) {
        BufferedReader br = new BufferedReader(new InputStreamReader(System.in));
        try {
            String st = br.readLine();
            System.out.println("Good job");
        } catch(e) {
            System.out.println("Wrong answer");
        } finally {
            br.close();
        }
    }
}
```

There are three problems. The first two are compile errors, so it doesn't even run.

## 1. The catch has no exception type

In Java, `catch` must be written as `catch (Type variable)`. Writing `catch (e)` like in JavaScript is a compile error.

```java
catch (e) { ... }            // compile error
catch (IOException e) { ... } // correct form
```

`readLine()` can throw `IOException`, so that's the type to write.

## 2. br.close() in finally also throws IOException

`close()` is also a method that can throw `IOException`. The `catch` of the `try` above does not cover the `finally` block, so without `throws IOException` on `main` you get an "unhandled exception" compile error.

There are two ways to fix it.

```java
// (1) add throws to main
public static void main(String[] args) throws IOException { ... }

// (2) use try-with-resources; close() is called automatically when the block ends
try (BufferedReader br = new BufferedReader(new InputStreamReader(System.in))) {
    String st = br.readLine();
} catch (IOException e) {
    ...
}
```

Why `BufferedReader` requires handling `IOException` is covered in this post.

[[java-input-output-comparison]]

## 3. It printed the expected text without converting anything

Even with the compile errors fixed, this code does not solve the problem.

- `readLine()` returns a `String` from the start. There is no step that turns an `int` into a `String`.
- It prints `Good job` no matter what the input is.
- `catch` runs when an **I/O error** happens, not when the answer is wrong, so printing `Wrong answer` there makes no sense.

## I fixed it, resubmitted, and it passed

I fixed only the two compile errors and submitted again.

```java
try {
    BufferedReader br = new BufferedReader(new InputStreamReader(System.in));
    String st = br.readLine();
    System.out.println("Good job");
} catch (IOException e) {
    System.out.println("Wrong answer");
}
```

- I wrote the exception type: `catch (IOException e)`.
- I removed `finally { br.close(); }`. Standard input is cleaned up when the program ends, so not closing it doesn't change the result.

This code passes. But **not because it converts anything.** HackerRank doesn't look at what the code does; it only compares standard output with the expected output. The expected output is `Good job` for every test, and this code always prints `Good job` whatever the input, so it passes every test.

|Item|What the judge checks|What this code did|
|---|---|---|
|Output|is it one line of `Good job`|always prints `Good job`|
|int → String conversion|not checked|not done|

Typing the output text by hand is the same mistake I made in the static initializer block problem, where I typed `java.lang.Exception: ...` myself.

[[hackerrank-java-static-initializer-block]]

## Doesn't readLine() turn the int into a String?

At first I thought `br.readLine()` read the entered int as a String, and that a failed conversion would jump to `catch`. Neither is true.

- **There is no int to convert.** Standard input is characters from the start. Typing `100` sends the characters `'1'`, `'0'`, `'0'`, and `readLine()` just collects them and returns `"100"`. No int-to-String conversion happens.
- **It doesn't check the content.** If you type `abc`, it returns `"abc"` as is, without an exception.
- **`IOException` is never caused by what you typed.** It only happens when reading the stream itself fails. That doesn't happen with HackerRank's test input, so this `catch` never runs.

```java
String st = br.readLine();       // "100" or "abc", no exception
int n = Integer.parseInt(st);    // NumberFormatException here if it's "abc"
String s = String.valueOf(n);    // this is the int → String conversion the problem asks for
```

This problem goes from String to int (`parseInt`) and back to String (`valueOf`). A single `readLine()` does neither step.

More on how `readLine()` behaves and what it throws is in this post.

[[java-input-output-comparison]]

# What the problem intended

The editor is empty, so you write the checking code too. Following the problem statement, the steps are:

1. Read the input as an **integer**.
2. **Convert** that integer **to a string.** This is the heart of the problem.
3. If the string correctly represents the original integer, print `Good job`; otherwise `Wrong answer`.

|Item|My solution|Intended solution|
|---|---|---|
|Input|reads a string from the start with `readLine()`|reads an `int` with `nextInt()`|
|Conversion|none|turns the `int` into a `String` with `String.valueOf(n)`|
|Printing `Good job`|unconditionally|after checking the conversion|
|Printing `Wrong answer`|when `IOException` happens|when the conversion is wrong|

# Solving it again

```java
import java.util.Scanner;

public class Solution {
    public static void main(String[] args) {
        Scanner in = new Scanner(System.in);
        int n = in.nextInt();
        in.close();

        String s = String.valueOf(n);

        if (n == Integer.parseInt(s)) {
            System.out.println("Good job");
        } else {
            System.out.println("Wrong answer.");
        }
    }
}
```

`Integer.parseInt(s)` turns the string back into an integer to compare with the original `n`. If the conversion is right, you get the same value.

`Integer.toString(n)` or `"" + n` instead of `String.valueOf(n)` gives the same result. The differences between the three are in this post.

[[java-int-to-string]]

# Summary

- A Java `catch` always needs an exception type (`catch (IOException e)`).
- `close()` called in `finally` also throws a checked exception, so handle it with `throws` or try-with-resources.
- `catch` runs when an exception happens, not when the answer is wrong.
- `readLine()` just returns the typed characters as a `String`; it doesn't convert int → String or check for numbers. The exception for "not a number" is `parseInt`'s `NumberFormatException`.
- HackerRank only compares standard output. Printing the expected text passes, but that is not solving the problem.
- When the editor is empty, turn the steps in the problem statement (read an integer → convert to string → check, then print) straight into code.
