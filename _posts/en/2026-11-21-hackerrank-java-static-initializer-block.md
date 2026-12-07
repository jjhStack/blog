---
title: "[HackerRank] Java Static Initializer Block"
date: 2026-11-21 13:00:00 +01:00
description: "My answer passed, but not the way the problem intended. Solving it again with a static initializer block and the Exception output format"
categories: [HackerRank, Java]
tags: [Java, Algorithm, HackerRank]
render_with_liquid: false
---

# Problem

[HackerRank - Java Static Initializer Block](https://www.hackerrank.com/challenges/java-static-initializer-block/problem)

Read the base `B` and height `H` of a parallelogram on two lines and print the area.
If either is 0 or less, print `java.lang.Exception: Breadth and height must be positive`.

|Input|Output|
|---|---|
|`1`, `3`|`3`|
|`-1`, `2`|`java.lang.Exception: Breadth and height must be positive`|

As the title says, it is practice for the **static initializer block**. The static keyword itself is covered in a separate post.

[[java-static]]

# My solution

```java
Scanner sc = new Scanner(System.in);
int a = sc.nextInt();
int b = sc.nextInt();
if (a < 1 || b < 1) {
    System.out.println("java.lang.Exception: Breadth and height must be positive");
} else {
    System.out.println(a * b);
}
```

It passed. The inputs are integers, so `a < 1` is the same as `a <= 0`, and the condition is right.
But it sidestepped both things the problem wanted me to practice.

1. I read and checked the input in `main`, not in a `static { }` block.
2. I typed the `java.lang.Exception: ...` text as a string instead of making an exception object.

# What the problem intended

|Item|My solution|Intended solution|
|---|---|---|
|Where input is read|inside `main`|inside a `static { }` block|
|Where values live|local variables in `main`|static variables `B`, `H`, `flag`|
|Handling 0 or less|`if` that prints a string|`throw new Exception(...)`, then `println(e)` in `catch`|
|The `java.lang.Exception: ` prefix|typed by hand|produced by `Exception.toString()`|
|What `main` does|input, check and output|prints the area only when `flag` is `true`|

## A static initializer block runs before main

Before calling `Solution.main()`, the JVM initializes the `Solution` class.
At that point the static field initializers and static blocks run **once, in the order they appear in the source**.

```
JVM initializes the Solution class
  └─ static field: flag = true
  └─ static { } block: read input, check, print exception
call main(String[])
  └─ if flag is true, print B * H
```

That's why `flag = true` has to be declared above the block: then the `false` the block sets is the value that stays.

## Why the output starts with java.lang.Exception

`System.out.println(e)` calls `e.toString()`, and `Throwable.toString()` returns a string in the form `fully.qualified.ClassName: message`.

```java
Exception e = new Exception("Breadth and height must be positive");
System.out.println(e); // java.lang.Exception: Breadth and height must be positive
```

The sample output simply shows that format. The point is to throw, catch and print an exception, not to memorize the text.

# Solving it again

The original HackerRank template gives `flag`, `B`, `H` and `main`, and you fill in the static block.

```java
import java.util.Scanner;

public class Solution {
    static boolean flag = true;
    static int B, H;

    static {
        Scanner sc = new Scanner(System.in);
        B = sc.nextInt();
        H = sc.nextInt();
        try {
            if (B <= 0 || H <= 0) {
                flag = false;
                throw new Exception("Breadth and height must be positive");
            }
        } catch (Exception e) {
            System.out.println(e);
        }
    }

    public static void main(String[] args) {
        if (flag) {
            int area = B * H;
            System.out.print(area);
        }
    }
}
```

`B`, `H` and `flag` are static so that the static block and `main`, a static method, can use them without an object.

# Summary

- Passing the tests does not mean you solved it the intended way. Look at what the title and template want you to practice first.
- A static initializer block runs once when the class is initialized; for the starting class, that is before `main`.
- Static field initializers and static blocks run in source order.
- `println(e)` prints `e.toString()`, whose format is `fully.qualified.ClassName: message`.

# Saying it out loud

> My first solution passed the tests, but it did not use a static initializer block. I read the input and checked the values inside `main`, and I typed the exception message as a plain string.

> In the intended solution, the static block reads the input when the class is initialized, before `main` runs. If a value is not positive, it throws an `Exception` and prints it, so `toString()` produces the `java.lang.Exception:` prefix.
