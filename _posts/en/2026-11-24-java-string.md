---
title: "[Java] Commonly used String methods"
date: 2026-11-24 10:00:00 +01:00
description: "String immutability and equals, then length, getting characters, searching, cutting, comparing (compareTo), case, trimming, replacing, splitting, joining and repeating, capitalizing the first letter, the split and replace traps, and StringBuilder"
categories: [Java]
tags: [Java, String]
render_with_liquid: false
---

`java.lang.String` is the class that holds a sequence of characters. You can use it without an `import`, and it has many methods. This post groups the **commonly used methods** by purpose. The full method list is in the official docs.

[[https://docs.oracle.com/en/java/javase/21/docs/api/java.base/java/lang/String.html]]

A problem that uses these methods is solved in this post.

[[hackerrank-java-strings-introduction]]

# Two things to know first

## String is immutable

Once a `String` object is created, its content never changes. Methods like `toUpperCase()`, `replace()` and `trim()` don't modify the original string; they **return a new string**. If you don't store the result in a variable, it's as if nothing happened.

```java
String s = "hello";
s.toUpperCase();          // result thrown away; s is still "hello"
s = s.toUpperCase();      // s is "HELLO"
```

## Compare contents with equals, not ==

`==` checks whether two references point to **the same object**. Even with the same content, different objects can give `false`.

```java
String a = "java";
String b = new String("java");
a == b;          // false (different objects)
a.equals(b);     // true  (same content)
```

For literals like `"java"`, the JVM reuses one object (the String pool), so `==` is sometimes `true` by accident. That's why it looks right in your tests and then fails on real input. Always compare string contents with `equals`.

If a variable can be `null`, put the constant first. `"yes".equals(input)` returns `false` without an exception even when `input` is `null`.

# At a glance

|Purpose|Method|Example (`s = "Hello"`)|Result|
|---|---|---|---|
|length|`length()`|`s.length()`|`5`|
|empty?|`isEmpty()`, `isBlank()`|`"  ".isBlank()`|`true`|
|one character|`charAt(i)`|`s.charAt(1)`|`'e'`|
|find position|`indexOf`, `lastIndexOf`|`s.indexOf("l")`|`2`|
|contains|`contains`, `startsWith`, `endsWith`|`s.startsWith("He")`|`true`|
|cut|`substring`|`s.substring(1, 3)`|`"el"`|
|equal?|`equals`, `equalsIgnoreCase`|`s.equalsIgnoreCase("hello")`|`true`|
|dictionary order|`compareTo`, `compareToIgnoreCase`|`s.compareTo("Help")`|`-4`|
|case|`toUpperCase`, `toLowerCase`|`s.toUpperCase()`|`"HELLO"`|
|trim both ends|`trim`, `strip`|`" hi ".strip()`|`"hi"`|
|replace|`replace`, `replaceAll`|`s.replace("l", "L")`|`"HeLLo"`|
|split|`split`|`"a,b".split(",")`|`["a", "b"]`|
|join|`String.join`, `+`, `concat`|`String.join("-", "a", "b")`|`"a-b"`|
|repeat|`repeat`|`"ab".repeat(3)`|`"ababab"`|
|to an array|`toCharArray`|`"hi".toCharArray()`|`['h', 'i']`|
|from other types|`String.valueOf`|`String.valueOf(12)`|`"12"`|
|format|`String.format`, `formatted`|`String.format("%03d", 7)`|`"007"`|

`isBlank`, `strip`, `repeat` and `lines` exist since Java 11, and `formatted` since Java 15. You can't use them on Java 8.

# Length and empty strings

```java
"Hello".length();    // 5
"".isEmpty();        // true  (length 0)
"  ".isEmpty();      // false (spaces are characters too)
"  ".isBlank();      // true  (true if only whitespace, Java 11+)
```

Arrays use `arr.length` (a field), strings use `s.length()` (a method), and lists use `list.size()`. All three differ, which trips people up often.

# Getting characters

Indexes start at **0**. The last character is at `length() - 1`. Going out of range throws `StringIndexOutOfBoundsException`.

```java
String s = "Hello";
s.charAt(0);                  // 'H'
s.charAt(s.length() - 1);     // 'o'
s.charAt(5);                  // StringIndexOutOfBoundsException

for (char c : s.toCharArray()) {   // loop over each character
    System.out.print(c);
}
```

`charAt` returns a `char`, not a `String`. A `char` behaves like a number in arithmetic, so `'a' + 1` is `98` and `(char) ('a' + 1)` is `'b'`. To turn a digit character into a number, use `c - '0'` (`'7' - '0'` is `7`).

# Searching

```java
String s = "banana";
s.indexOf("an");         // 1  (first position)
s.indexOf("an", 2);      // 3  (search from index 2)
s.lastIndexOf("an");     // 3  (last position)
s.indexOf("x");          // -1 (-1 if not found)

s.contains("nan");       // true
s.startsWith("ba");      // true
s.endsWith("na");        // true
```

`indexOf` returns `-1` instead of throwing when nothing is found. Passing that straight into `substring` can throw because of the `-1`, so check it first.

# Cutting: substring

`substring(begin, end)` cuts from `begin` up to **just before** `end`. Leave out `end` to go to the end.

```java
String s = "Hello";
s.substring(1, 3);   // "el"   (characters 1 and 2)
s.substring(1);      // "ello"
s.substring(0, 0);   // ""
```

The cut length is `end - begin`. Just remember that the end is not included.

# Comparing

## equals and equalsIgnoreCase

```java
"Java".equals("java");             // false
"Java".equalsIgnoreCase("java");   // true
```

## compareTo: dictionary order

Strings can't be compared with `>` and `<` like numbers; that's a compile error. For dictionary order, use `a.compareTo(b)` and look at the **sign** of the result.

|Result|Meaning|
|---|---|
|negative|`a` comes **before** `b` in the dictionary|
|0|the two strings are equal|
|positive|`a` comes **after** `b` in the dictionary (lexicographically greater)|

It compares one character at a time from the start, and at the **first differing character** it returns the difference of their Unicode values. If one string is the beginning of the other (a prefix), it returns the **difference in length**.

```java
"hello".compareTo("java");   // 'h'(104) - 'j'(106) = -2
"java".compareTo("hello");   //  2
"app".compareTo("apple");    //  3 - 5 = -2
```

The `Comparable` contract only guarantees the **sign**. Other types' `compareTo` may return only `-1`, `0` and `1`, so in code decide only with `> 0` and `< 0`.

Comparing lengths is not dictionary order. `"z"` is one character, but it comes after `"apple"` in the dictionary.

## Upper case comes before lower case

`compareTo` compares by Unicode value. Upper-case `A` to `Z` (65 to 90) are smaller than lower-case `a` to `z` (97 to 122), so `"Zoo"` comes before `"apple"`. To ignore case, use `compareToIgnoreCase`.

```java
"Zoo".compareTo("apple");             // -7
"Zoo".compareToIgnoreCase("apple");   // positive
```

# Changing case

```java
"Hello".toUpperCase();   // "HELLO"
"Hello".toLowerCase();   // "hello"
```

`toUpperCase()` with no argument uses the JVM's default Locale rules. In a Turkish Locale, `"i".toUpperCase()` becomes the dotted `"İ"`, not `"I"`. When changing keys or commands that have nothing to do with language, fix it with `toUpperCase(Locale.ROOT)`. Other cases where the Locale changes the result are in this post.

[[java-numberformat]]

## Capitalizing only the first letter

The standard library has no method that changes only the first letter. Split off the first letter, change it, and join it back with the rest.

```java
String s = "hello";
String cap = s.substring(0, 1).toUpperCase() + s.substring(1);   // "Hello"
```

|Code|Result|
|---|---|
|`s.substring(0, 1)`|`"h"`|
|`.toUpperCase()`|`"H"`|
|`s.substring(1)`|`"ello"`|
|`+`|`"Hello"`|

You can also do it with a `char`. `char + String` gives a string, but `char + char` is numeric addition, so be careful.

```java
String cap2 = Character.toUpperCase(s.charAt(0)) + s.substring(1);   // "Hello"
```

`substring(0, 1)` or `charAt(0)` on an empty string throws, so check first if the input can be empty.

```java
static String capitalize(String s) {
    if (s == null || s.isEmpty()) return s;
    return s.substring(0, 1).toUpperCase() + s.substring(1);
}
```

The Apache Commons Lang library has `StringUtils.capitalize`, which does the same.

# Trimming both ends: trim and strip

```java
"  hi  ".trim();            // "hi"
"  hi  ".strip();           // "hi"   (Java 11+)
"  hi  ".stripLeading();    // "hi  "
"  hi  ".stripTrailing();   // "  hi"
```

**Spaces in the middle are not removed.** `" a b ".trim()` is `"a b"`.

|Item|`trim()`|`strip()`|
|---|---|---|
|Removes|characters with code `U+0020` or lower|every character Unicode defines as whitespace|
|Full-width space `U+3000`|not removed|removed|

In new code, `strip()` is more accurate.

# Replacing: replace and replaceAll

```java
"banana".replace("a", "o");        // "bonono"  (replaces all)
"banana".replace('a', 'o');        // "bonono"
"a1b22c".replaceAll("[0-9]", "");  // "abc"     (regex)
"a1b22c".replaceFirst("[0-9]", "");// "ab22c"   (only the first, regex)
```

|Method|First argument|How many it replaces|
|---|---|---|
|`replace`|literal text|**all**|
|`replaceAll`|regex|all|
|`replaceFirst`|regex|the first one|

Because of the names, it's easy to think `replace` changes one and `replaceAll` changes all. Both change all. The difference is **whether it uses a regex**. `replaceAll(".", "")` removes **every character**, not dots (`.` means any character in a regex). To remove dots, use `replace(".", "")`.

# Splitting: split

`split` splits a string by a separator and returns a `String[]`. The argument is a **regex**.

```java
"a,b,c".split(",");          // ["a", "b", "c"]
"a  b c".split(" ");         // ["a", "", "b", "c"]  empty string between two spaces
"a  b c".split("\\s+");      // ["a", "b", "c"]      several spaces as one
"1.2.3".split("\\.");        // ["1", "2", "3"]
"1.2.3".split(".");          // []  every character becomes a separator
```

Characters with a special meaning in regex, `. | * + ? ( ) [ ] { } \ ^ $`, need `\\` in front. `"a|b".split("|")` also unexpectedly splits into single characters.

Empty strings at the end are dropped. To keep them, pass a negative second argument.

```java
"a,b,,".split(",");          // ["a", "b"]
"a,b,,".split(",", -1);      // ["a", "b", "", ""]
" a b".split(" ");           // ["", "a", "b"]  the leading empty string stays
```

To avoid the leading empty string, `strip()` first.

# Joining

```java
"Hello" + " " + "Java";               // "Hello Java"
"Hello".concat(" Java");              // "Hello Java"
String.join(", ", "a", "b", "c");     // "a, b, c"
String.join("-", List.of("x", "y"));  // "x-y"
```

When `+` is mixed with numbers, it's evaluated left to right. `1 + 2 + "a"` is `"3a"`, and `"a" + 1 + 2` is `"a12"`.

## In loops, use StringBuilder

Since `String` is immutable, `+=` in a loop creates a new string every time. When you join a lot, use `StringBuilder`.

```java
StringBuilder sb = new StringBuilder();
for (int i = 0; i < 5; i++) {
    sb.append(i).append(' ');
}
String result = sb.toString();        // "0 1 2 3 4 "

new StringBuilder("abc").reverse().toString();   // "cba"
```

`String` has no `reverse()`. To reverse a string, use `StringBuilder` too.

# Repeating: repeat

```java
"ab".repeat(3);    // "ababab"  (Java 11+)
"-".repeat(10);    // "----------"
```

# Converting from other types

```java
String.valueOf(123);        // "123"
String.valueOf(3.14);       // "3.14"
String.valueOf(true);       // "true"
String.valueOf(new char[]{'h', 'i'});   // "hi"

Integer.parseInt("123");    // 123 (String → int)
```

Going back and forth between int and String is covered separately.

[[java-int-to-string]]

# Formatting: format

```java
String.format("%s is %d years old", "Kim", 20);   // "Kim is 20 years old"
String.format("%.2f", 3.14159);                    // "3.14"
"%05d".formatted(42);                              // "00042" (Java 15+)
```

Format specifiers are covered in this post.

[[java-string-formatting]]

# Other methods worth knowing

|Method|What it does|Example|
|---|---|---|
|`matches(regex)`|whether the whole string matches a regex|`"123".matches("\\d+")` → `true`|
|`chars()`|characters as an `IntStream`|`"aab".chars().filter(c -> c == 'a').count()` → `2`|
|`lines()`|a `Stream` of lines (Java 11+)|`"a\nb".lines().count()` → `2`|
|`indent(n)`|adds n spaces before each line (Java 12+)|`"a".indent(2)` → `"  a\n"`|
|`intern()`|returns the String pool object|rarely needed|

# Summary

- `String` is immutable. Methods return a new string, so store the result in a variable.
- Compare contents with `equals`. `==` checks whether it's the same object.
- Indexes start at 0, and `substring(b, e)` goes up to just before `e`. `indexOf` returns `-1` when nothing is found.
- Compare dictionary order by the **sign** of `compareTo`. Upper case comes before lower case.
- First letter only: `s.substring(0, 1).toUpperCase() + s.substring(1)`.
- `trim`/`strip` remove only both ends. In new code, `strip` is more accurate.
- `replace` also replaces all. The difference from `replaceAll` is the regex. `split`'s argument is a regex too, so `.` and `|` need `\\`.
- Use `StringBuilder` for repeated joining or reversing.
- `isBlank`, `strip`, `repeat` and `lines` exist since Java 11.

# Saying it out loud

> Strings in Java are immutable, so methods like toUpperCase and replace return a new string instead of changing the original, and I compare their contents with equals rather than the double-equals operator.

> I use compareTo for lexicographic order, substring and indexOf to cut and search, and split, which takes a regular expression, so I escape a dot as a double backslash followed by a dot.
