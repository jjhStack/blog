---
title: "[HackerRank] Java Strings Introduction"
date: 2026-11-24 10:30:00 +01:00
description: "Print the total length of two strings, compare them in dictionary order, and capitalize the first letters. Solved with compareTo and substring"
categories: [HackerRank, Java]
tags: [Java, Algorithm, HackerRank]
render_with_liquid: false
---

# Problem

[HackerRank - Java Strings Introduction](https://www.hackerrank.com/challenges/java-strings-introduction/problem)

Read two lowercase strings `A` and `B` and print three lines.

1. The sum of the lengths of `A` and `B`
2. `Yes` if `A` is **lexicographically greater** than `B` (comes after `B` in a dictionary), otherwise `No`
3. `A` and `B` with their first letters capitalized, separated by one space

|Input|Output|
|---|---|
|`hello`<br>`java`|`9`<br>`No`<br>`Hello Java`|

`"hello"` comes before `"java"` in a dictionary, so `A` is not greater. That's why the answer is `No`.

# 1. Checking dictionary order

You can't compare strings with `>`; use `compareTo`. If `A.compareTo(B)` is **positive**, `A` comes later in the dictionary, which means it is lexicographically greater.

```java
"hello".compareTo("java");   // 'h' - 'j' = -2, negative → No
"java".compareTo("hello");   // 2, positive → Yes
```

```java
System.out.println(A.compareTo(B) > 0 ? "Yes" : "No");
```

# 2. Capitalizing only the first letter

Upper-case only the first character (`substring(0, 1)`) with `toUpperCase()` and append the rest (`substring(1)`).

```java
String capA = A.substring(0, 1).toUpperCase() + A.substring(1);   // "Hello"
```

`String` is immutable, so calling `A.toUpperCase()` alone leaves `A` unchanged. Store the result in a new variable.

How `compareTo` calculates its result, the order of upper and lower case, handling empty strings, and other common String methods are in the post below.

[[java-string]]

# Solution

```java
import java.util.Scanner;

public class Solution {

    public static void main(String[] args) {
        Scanner sc = new Scanner(System.in);
        String A = sc.next();
        String B = sc.next();
        sc.close();

        System.out.println(A.length() + B.length());
        System.out.println(A.compareTo(B) > 0 ? "Yes" : "No");

        String capA = A.substring(0, 1).toUpperCase() + A.substring(1);
        String capB = B.substring(0, 1).toUpperCase() + B.substring(1);
        System.out.println(capA + " " + capB);
    }
}
```

The input only has lowercase English letters, so empty strings and mixed-case comparison are not a concern here.

How `Scanner.next()` reads one word at a time, split by spaces and line breaks, is in this post.

[[java-scanner]]

# Summary

- The total length is `A.length() + B.length()`.
- "Lexicographically greater" means dictionary order, not length. `A.compareTo(B) > 0` means `Yes`. Equal strings give `No`.
- Match the output text exactly, including case.
- Capitalize only the first letter: `s.substring(0, 1).toUpperCase() + s.substring(1)`.

# Saying it out loud

> Lexicographic order means dictionary order, not length, so I check whether A comes after B with A.compareTo(B) > 0.

> I capitalized each word by upper-casing the first character with substring(0, 1) and appending the rest with substring(1).
