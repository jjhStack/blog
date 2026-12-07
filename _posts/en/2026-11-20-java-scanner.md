---
title: "[Java] The Scanner class"
date: 2026-11-20 09:30:00 +01:00
description: "Tokens and lines in Scanner, its main methods, the nextInt()-then-nextLine() trap, and how it differs from BufferedReader"
categories: [Java]
tags: [Java]
render_with_liquid: false
---

`Scanner` is not a function but a **class**. You create an object with `new Scanner(...)` and call its **methods**.

# What is Scanner?

A class in the `java.util` package that reads input and splits it into the types you want (parsing).
Where it reads from is decided by the input source you pass to the constructor.

```java
import java.util.Scanner;

Scanner sc = new Scanner(System.in);          // standard input (keyboard)
Scanner sc2 = new Scanner("10 20 30");        // a string
Scanner sc3 = new Scanner(new File("a.txt")); // a file (FileNotFoundException must be handled)
```

# Tokens and lines

This is the most important idea for understanding Scanner.

- **token**: a chunk separated by whitespace (space, tab, line break)
- **line**: the whole string up to a line break (`\n`)

For the input `Hello world`, there are two tokens, `Hello` and `world`, and one line, `Hello world`.

# Main methods

## Reading methods

|Method|What it reads|Return type|
|---|---|---|
|`next()`|the next single token|`String`|
|`nextInt()`|the next token, parsed as an integer (throws if it can't)|`int`|
|`nextLong()`|the next token, parsed as a long (throws if it can't)|`long`|
|`nextDouble()`|the next token, parsed as a floating-point number (throws if it can't)|`double`|
|`nextBoolean()`|the next token, parsed as a boolean (throws if it can't)|`boolean`|
|`nextLine()`|from the current position to the end of the line (before the line break)|`String`|

`nextInt()` **does not search for the next integer.** It takes the very next token and tries to turn it into an `int`. The details are below in [When a token has the wrong type](#when-a-token-has-the-wrong-type).

## Checking methods

These **only check**, without reading. They don't consume anything.

|Method|What it checks|
|---|---|
|`hasNext()`|is there another token|
|`hasNextInt()`|is the next token an integer|
|`hasNextDouble()`|is the next token a floating-point number|
|`hasNextLine()`|is there another line|

Use `hasNextX()` as a pair with `nextX()`.

- reading a value of the wrong type with `nextInt()` throws `InputMismatchException`
- reading when there is nothing left throws `NoSuchElementException`

```java
if (sc.hasNextInt()) {
    int n = sc.nextInt();
} else {
    System.out.println("Not an integer");
}
```

# When a token has the wrong type

`nextInt()` does not skip ahead to find an integer. If the input is `ddd 1 101.1101`, it tries to turn the first token `ddd` into an integer and fails.

```java
Scanner sc = new Scanner("ddd 1 101.1101");
sc.nextInt();      // InputMismatchException: "ddd" is not an integer
```

The token that failed **is not consumed; it stays where it was.** So if you catch the exception and call `nextInt()` again, it fails on `ddd` again. To skip it, take it out yourself with `next()`.

Here is what I got when I ran it.

|Step|Call|Result|
|---|---|---|
|1|`nextInt()`|`InputMismatchException` (`ddd` is still there)|
|2|`next()`|`"ddd"`|
|3|`nextInt()`|`1`|
|4|`nextInt()`|`InputMismatchException` (`101.1101` is not an integer)|
|5|`nextDouble()`|`101.1101`|

The other way around, `nextDouble()` also reads an integer token like `1` (as `1.0`), because an integer can be read as a floating-point number.

If you really want "the next integer", check with `hasNextInt()` and throw away tokens that aren't.

```java
Scanner sc = new Scanner("ddd 1 101.1101");
while (sc.hasNext() && !sc.hasNextInt()) {
    sc.next();                 // drop tokens that are not integers
}
int n = sc.nextInt();          // 1
```

## nextDouble() and locale

How numbers are parsed follows the Scanner's locale. With the default locale `en_US` it reads `3.1415`, but in a locale that uses a comma as the decimal point (e.g. `pt-PT`), `3.1415` throws `InputMismatchException`. If the result could depend on the environment, fix the locale.

```java
Scanner sc = new Scanner(System.in).useLocale(Locale.US);
```

# The nextInt()-then-nextLine() trap

With this input

```
42
Hello world
```

```java
int n = sc.nextInt();       // 42
String s = sc.nextLine();   // "" ← empty string
```

`nextInt()` reads only `42` and leaves the line break `\n` after it.
So `nextLine()` hits that leftover `\n`, reads an empty line and stops.

Calling `nextLine()` once more to throw away the leftover line break fixes it.

```java
int n = sc.nextInt();
sc.nextLine();              // drop the leftover \n
String s = sc.nextLine();   // "Hello world"
```

Token methods like `nextInt()`, `nextDouble()` and `next()` all have the same issue.
**Be suspicious whenever `nextLine()` follows a token method.**

# Changing the delimiter

The default delimiter is whitespace, but `useDelimiter()` changes it.

```java
Scanner sc = new Scanner("apple,banana,cherry");
sc.useDelimiter(",");
while (sc.hasNext()) {
    System.out.println(sc.next());  // apple / banana / cherry
}
```

# close() and a warning

```java
sc.close();
```

This releases the resource. But closing a Scanner that wraps `System.in` **also closes `System.in` itself**, and you can't read input after that.
So the rule is to **create one Scanner and keep using it** for the whole program. Don't create `new Scanner(System.in)` in every method.

# Scanner vs BufferedReader

Scanner is convenient but **slow**, because it uses regular expressions internally. In coding tests with large input it can time out, so people use `BufferedReader`.

```java
BufferedReader br = new BufferedReader(new InputStreamReader(System.in));
String line;
while ((line = br.readLine()) != null) {   // null at EOF
    int n = Integer.parseInt(line);
}
```

|Item|Scanner|BufferedReader|
|---|---|---|
|Speed|slow|fast|
|Type conversion|automatic (`nextInt()` etc.)|manual (`Integer.parseInt()`)|
|EOF check|`hasNextLine()`|`readLine() == null`|
|Exception handling|not needed|`IOException` must be handled|
|Used for|learning, small input|large input, coding tests|

# Key terms

|Term|Meaning|
|---|---|
|token / delimiter|a chunk of input / what separates chunks|
|parse|interpret a string as a specific type|
|InputMismatchException|thrown when the type doesn't match; the failed token is not consumed|
|locale|regional setting that decides number format (decimal point, thousands separator)|
|NoSuchElementException|thrown when there is nothing left to read|
|leftover newline|the line break left behind after `nextInt()`|
|buffered I/O|input/output that uses a buffer|

> Scanner is convenient because it parses tokens into types like int or double, but it's slower since it uses regular expressions internally. BufferedReader reads raw lines quickly, so it's better for large inputs, but I have to parse the values myself.
