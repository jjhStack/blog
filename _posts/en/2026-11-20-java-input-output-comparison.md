---
title: "[Java] Comparing I/O classes: Scanner, BufferedReader, println, BufferedWriter"
date: 2026-11-20 09:40:00 +01:00
description: "Input with Scanner and BufferedReader, output with System.out, printf, StringBuilder, BufferedWriter and PrintWriter. Usage, speed and the flush trap compared"
categories: [Java]
tags: [Java]
render_with_liquid: false
---

There are many ways to read standard input and write standard output in Java.
Here I pick the ones common in coding tests and compare them, split into **input** and **output**.

All code and timings in this post come from running on JDK 21. The timings are from my machine, so look at **how big the differences are**, not the absolute numbers.

# At a glance

|Input class|Reads by|Speed|Mostly used for|
|---|---|---|---|
|`Scanner`|token, line|slow|learning, small input|
|`BufferedReader`|line|fast|large input, coding tests|

|Output method|How it writes|Speed|Mostly used for|
|---|---|---|---|
|`System.out.println`|one line at a time|slow for lots of output|small output|
|`System.out.printf`|a formatted string|slow for lots of output|when you need widths or alignment|
|`StringBuilder` + one print|collects, prints once|fast|lots of output|
|`BufferedWriter`|collects in a buffer|fast|lots of output|
|`PrintWriter`|collects in a buffer (`printf` available)|fast|lots of output that also needs formatting|

# Input: Scanner vs BufferedReader

## Scanner

```java
Scanner sc = new Scanner(System.in);
int n = sc.nextInt();
double d = sc.nextDouble();
String word = sc.next();
String line = sc.nextLine();
```

- Reads whitespace-separated **tokens** and converts them to types like `int` and `double`.
- No exception handling (`throws`) needed.
- Slow, because it parses tokens with regular expressions internally.
- Has the `nextInt()`-then-`nextLine()` trap, wrong-type tokens, and locale issues.

The details are in the Scanner post.

[[java-scanner]]

## BufferedReader

```java
BufferedReader br = new BufferedReader(new InputStreamReader(System.in));
int n = Integer.parseInt(br.readLine());          // one number per line

StringTokenizer st = new StringTokenizer(br.readLine());  // several per line
int a = Integer.parseInt(st.nextToken());
int b = Integer.parseInt(st.nextToken());
```

- Reads by **line**, and the result is always a `String`. Convert types yourself with `Integer.parseInt()` and similar.
- If a line has several values, split them yourself with `StringTokenizer` or `split()`.
- `readLine()` can throw `IOException`, so add `throws IOException` to `main` or wrap it in `try-catch`.
- At the end of input (EOF), `readLine()` returns `null`.

```java
String line;
while ((line = br.readLine()) != null) {
    // process one line at a time
}
```

### readLine() does not "convert" numbers into strings

What comes in on standard input is **characters** from the start. Typing `100` sends `'1'`, `'0'`, `'0'` and a line break to the program. There is no `int` 100 anywhere.
`readLine()` just collects those characters up to the line break and returns a `String`; it does not check whether the content is a number.

|Input|`readLine()` result|Exception|
|---|---|---|
|`100`|`"100"`|none|
|`abc`|`"abc"`|none|
|(empty line)|`""`|none|
|end of input (EOF)|`null`|none|

`IOException` only happens when reading the stream itself fails (for example, the stream was closed). It is not thrown because the input looks wrong.
The exception you get from a non-number string is the `NumberFormatException` thrown by `Integer.parseInt()`.

```java
String s = br.readLine();     // "abc" → stays "abc", no exception
int n = Integer.parseInt(s);  // NumberFormatException here
```

`NumberFormatException` is not a subclass of `IOException`, so `catch (IOException e)` does not catch it.

### read() reads one character and returns it as an int

If `readLine()` reads a line, `read()` reads **one character**. What matters is that it returns an `int`, not a `char`.

|Item|`read()`|`readLine()`|
|---|---|---|
|Reads|1 character|1 line (up to the line break)|
|Return type|`int`|`String`|
|Value returned|the character's code (0 to 65535)|the line's content (without the line break)|
|End of input (EOF)|`-1`|`null`|
|Line breaks|`'\n'` (10) is read as a character too|treated as the end of the line and dropped|

It returns an `int` so it can signal EOF. A `char` can only hold 0 to 65535, so there is no separate value left for "no more characters". So character codes are returned as 0 or more, and EOF as `-1`.

With the input `100`, calling `read()` three times gives each character's code, not the number 100.

```java
int c1 = br.read(); // 49  ('1')
int c2 = br.read(); // 48  ('0')
int c3 = br.read(); // 48  ('0')
int c4 = br.read(); // 10  ('\n'), or -1 at end of input
```

Cast to `char` to use it as a character, or subtract `'0'` to use it as a single digit.

```java
char ch = (char) c1;  // '1'
int digit = c1 - '0'; // 1
```

The pattern for reading one character at a time until EOF:

```java
int c;
while ((c = br.read()) != -1) {
    System.out.print((char) c);
}
```

There is also `read(char[] buf, int off, int len)`, which reads several characters into an array at once. It returns how many characters it actually read, or `-1` at EOF.

There is also `System.in.read()`, but that is an `InputStream` method, so it reads **bytes** (0 to 255), not characters. Characters made of several bytes, like Korean, are not read in one call. With `BufferedReader`, the `InputStreamReader` turns bytes into characters, so one `read()` reads one character.

## Splitting a line: StringTokenizer vs split

|Item|`StringTokenizer`|`split("\\s+")`|
|---|---|---|
|Separator|whitespace characters (space, tab, line break)|a regular expression|
|Consecutive spaces|treated as one automatically|treated as one with `\\s+`|
|Leading spaces|ignored|produce an empty string (needs `trim()`)|
|Speed|fast|relatively slow, since it's a regex|

Splitting on a single space, like `split(" ")`, mixes in empty strings. When I ran it:

```java
" 10  20".split(" ");                 // [, 10, , 20]
"10  20\t30" → StringTokenizer        // 10, 20, 30
```

## Speed comparison

I read 1 million integers (10 per line) and summed them.

|Method|Time|
|---|---|
|`Scanner.nextInt()`|about 500 to 570 ms|
|`BufferedReader` + `StringTokenizer`|about 85 to 95 ms|

`BufferedReader` was 5 to 6 times faster. With a few dozen inputs you won't notice; with hundreds of thousands, it can decide whether you time out.

## Input comparison summary

|Item|Scanner|BufferedReader|
|---|---|---|
|Reads by|token, line|line|
|Type conversion|automatic (`nextInt()` etc.)|manual (`Integer.parseInt()`)|
|EOF check|`hasNext()`, `hasNextLine()`|`readLine() == null`|
|Exception handling|not needed|`IOException` must be handled|
|Speed|slow|fast|
|`nextLine()` after `nextInt()` trap|yes|no (always by line)|

# Output: println, printf, StringBuilder, BufferedWriter, PrintWriter

## System.out.println / printf

```java
System.out.println(42);
System.out.printf("%-15s%03d%n", "java", 7);
```

- The simplest. Nothing to close or flush.
- `System.out` is a `PrintStream`, and every `println` sends its content out immediately (flush). That's why printing hundreds of thousands of lines is slow.
- `printf` format specifiers are covered separately.

[[java-string-formatting]]

## Collect in a StringBuilder and print once

```java
StringBuilder sb = new StringBuilder();
for (int i = 0; i < n; i++) {
    sb.append(i).append('\n');
}
System.out.print(sb);
```

- Collects the text in memory and prints it only once at the end.
- Fast without extra classes or exception handling, so it's popular in coding tests.
- If you need formatting, use `sb.append(String.format(...))`.

## BufferedWriter

```java
BufferedWriter bw = new BufferedWriter(new OutputStreamWriter(System.out));
bw.write(String.valueOf(42));   // write(int) writes a character code, not a number
bw.newLine();
bw.flush();                     // required
```

- Collects in a buffer and sends it out when the buffer is full or you call `flush()`.
- It's safest to think of `write()` as taking only strings. `bw.write(42)` writes `*`, the character with code 42, not the number 42.
- `IOException` must be handled.

## PrintWriter

```java
PrintWriter pw = new PrintWriter(System.out);
pw.println(42);
pw.printf("%-15s%03d%n", "java", 7);
pw.flush();                     // required
```

- Uses a buffer like `BufferedWriter`, and you can also use `println` and `printf`.
- It does not throw `IOException`.

## Forget flush() and nothing comes out

With `BufferedWriter` and `PrintWriter`, if you don't call `flush()` or `close()`, whatever is left in the buffer **is never printed and is lost.** When I ran it:

|Code|Output|
|---|---|
|`println` with `PrintWriter`, then end|(nothing)|
|`write` with `BufferedWriter`, then end|(nothing)|
|`write` with `BufferedWriter`, then `flush()`|printed normally|

If the output is completely empty, suspect `flush()` first.

## Speed comparison

I printed 1 million lines, from 0 to 999,999.

|Method|Time|
|---|---|
|`System.out.println` 1 million times|about 440 ms|
|collect in `StringBuilder`, print once|about 50 ms|
|`BufferedWriter` + `flush()` at the end|about 60 ms|

Collecting and sending out at once was 7 to 9 times faster than calling `println` repeatedly.

## Output comparison summary

|Item|`println`/`printf`|`StringBuilder`|`BufferedWriter`|`PrintWriter`|
|---|---|---|---|---|
|Buffering|sends every line right away|you collect it|yes|yes|
|Needs `flush()`|no|no (`print` at the end)|yes|yes|
|Formatting (`printf`)|yes|via `String.format`|via `String.format`|yes|
|Exception handling|not needed|not needed|`IOException` required|not needed|
|Speed (lots of output)|slow|fast|fast|fast|

# Which to use

|Situation|Input|Output|
|---|---|---|
|little I/O, learning|`Scanner`|`System.out.println`, `printf`|
|lots of input|`BufferedReader` + `StringTokenizer`|-|
|lots of output|-|`StringBuilder` or `BufferedWriter`|
|lots of output that also needs formatting|-|`PrintWriter`|

A combination often used for coding tests:

```java
import java.io.*;
import java.util.*;

public class Main {
    public static void main(String[] args) throws IOException {
        BufferedReader br = new BufferedReader(new InputStreamReader(System.in));
        StringBuilder sb = new StringBuilder();

        int n = Integer.parseInt(br.readLine());
        for (int i = 0; i < n; i++) {
            StringTokenizer st = new StringTokenizer(br.readLine());
            int a = Integer.parseInt(st.nextToken());
            int b = Integer.parseInt(st.nextToken());
            sb.append(a + b).append('\n');
        }

        System.out.print(sb);
    }
}
```

# Summary

- Input splits into `Scanner` (convenient, slow) and `BufferedReader` (manual conversion, fast). With lots of input, use `BufferedReader`.
- `BufferedReader` returns a `String` per line, and `null` at EOF. Split the values on a line with `StringTokenizer`.
- `readLine()` doesn't convert or check numbers. The exception for "not a number" is `parseInt`'s `NumberFormatException`.
- `BufferedReader.read()` returns one character's code as an `int`, and `-1` at EOF. Reading the input `100` gives `49`, `48`, `48`.
- `System.out.println` sends every line right away, so it's slow for lots of output.
- For lots of output, collect it in a `StringBuilder`, or use `BufferedWriter` or `PrintWriter`.
- With `BufferedWriter` and `PrintWriter`, forgetting `flush()` loses the output.
- `BufferedWriter.write(int)` writes a character code, not a number.

# Saying it out loud

> Scanner is convenient because it splits the input into tokens and converts them to types like int, but it is slow. BufferedReader reads whole lines as strings, so I have to parse them myself, but it is much faster for large inputs.

> `BufferedReader.read()` reads a single character and returns its code as an `int`, or `-1` at the end of the stream. It returns an `int` instead of a `char` so that it can use `-1` to mean "no more input".

> For output, calling System.out.println many times is slow because it flushes on every line. I collect the output in a StringBuilder or use a BufferedWriter, and I must remember to call flush, or nothing will be printed.
