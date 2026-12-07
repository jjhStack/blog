---
title: "[CS] How the C standard library, Java and the operating system connect"
date: 2026-11-20 09:45:00 +01:00
description: "Questions that came up while reading about EOF. What the C standard library is, and how Java and operating systems relate to C"
categories: [CS]
tags: [C, Java, OS]
render_with_liquid: false
---

While reading the Wikipedia article on EOF, I came across the phrase "In the C standard library".
Looking up what the C standard library is led to questions about Java and operating systems, so I'm writing it all down here.

[[hackerrank-java-end-of-file]]

# What is the C standard library?

A **set of basic functions, macros and types** defined by the C language standard (ISO C). It is also called **libc**.
The standard guarantees you can use it the same way anywhere there is a C compiler.

## What each header does

|Header|What it does|Examples|
|---|---|---|
|`<stdio.h>`|input and output|`printf`, `scanf`, `fopen`, `getchar`, `EOF`|
|`<stdlib.h>`|memory, conversion, exit|`malloc`, `free`, `atoi`, `exit`|
|`<string.h>`|string/memory handling|`strlen`, `strcpy`, `memcpy`|
|`<math.h>`|math functions|`sqrt`, `sin`, `pow`|
|`<ctype.h>`|character tests|`isdigit`, `toupper`|
|`<time.h>`|time|`time`, `clock`|

## The specification and the implementation are different

The standard only defines **the specification: "these functions must exist and behave like this"**. The actual code is separate on each platform.

- Linux: glibc, musl
- Windows: MSVCRT, UCRT
- macOS: libSystem

## EOF is a macro of the C standard library

- `EOF` is a macro defined in `<stdio.h>`, usually with the value `-1`. The standard only says it is "a negative `int`".
- Input functions like `getchar()` and `fgetc()` return it when there is no more data or an error happens.
- EOF is **not a character actually stored in the file.** It is a **signal value** the function uses to say "it's over".

```c
#include <stdio.h>

int main(void) {
    int c;                          // int, not char
    while ((c = getchar()) != EOF) {
        putchar(c);
    }
    return 0;
}
```

There is a reason `c` is an `int`. `getchar()` returns a normal character from 0 to 255 **or** `EOF` (-1).
If you store it in a `char`, you may not be able to tell the byte value 255 apart from EOF.

[[https://en.wikipedia.org/wiki/End-of-file]]

# How Java relates to the C standard library

**Not directly, but they are connected underneath.**

## Each has its own standard library

|Item|C|Java|
|---|---|---|
|Standard library|C standard library (libc)|Java class library (JDK API)|
|How to bring it in|`#include <stdio.h>`|`import java.io.*;`|
|Printing|`printf()`|`System.out.println()`|
|Reading files|`fopen`, `fgetc`|`FileInputStream`, `BufferedReader`|
|Memory|`malloc` / `free` (managed by you)|`new` + GC (managed automatically)|

You can't call `printf` or `malloc` directly from Java code.

## But they connect underneath

When a Java program reads a file, it roughly goes through these layers.

```
[ my Java code ]            FileInputStream.read()
       ↓
[ Java standard library ]   java.io classes
       ↓  (native methods, JNI)
[ JVM (written in C/C++) ]  HotSpot and others
       ↓
[ C standard library ]      glibc / Windows UCRT
       ↓
[ operating system ]        read() system call / ReadFile
```

- **The JVM itself is a C/C++ program**, so it depends on the OS's C runtime.
- File and network features in the Java library end up in C code through `native` methods.
- To call a C function directly from Java, use **JNI** or the **FFM API** (a final feature since Java 22).

## Java inherited the EOF convention from C

Java has no constant named `EOF`, but it works the same way.

```java
int c;                                   // an int, like in C
while ((c = System.in.read()) != -1) {   // -1 = end of stream
    System.out.print((char) c);
}
```

- `InputStream.read()` returns a byte from 0 to 255, and `-1` at the end. Just like C's `getchar()`.
- The return type is `int` rather than `byte` for the same reason as in C: normal data and the "end" signal must be told apart.
- Java also has its own ways. `BufferedReader.readLine()` returns `null` at the end, `Scanner.hasNextLine()` returns `false`, and `DataInputStream` throws `EOFException`.

[[java-scanner]]

# Do operating systems run only on C?

No. **The major OS kernels are mainly *written* in C, that's all.**

## The CPU doesn't know C

```
C / C++ / Rust / assembly source code
        ↓  compiler
   machine code (instructions of 0s and 1s)
        ↓
       the CPU runs it
```

C is a language people use **to write** an OS. Once compiled, C and Rust alike become machine code, and the CPU only runs that machine code.

## Real operating systems use several languages

|OS|Main languages|
|---|---|
|Linux kernel|C + assembly, Rust (partly allowed since 6.1)|
|Windows kernel|C, C++, assembly, some Rust recently|
|macOS / iOS (XNU)|C, C++ (IOKit driver framework), assembly|
|Android|Java/Kotlin framework on top of the Linux kernel (C), some Rust|
|Fuchsia (Google)|C++, Rust|
|Redox OS|almost entirely Rust|

## What C can't express is written in assembly

Work that has to touch the CPU directly can't be expressed in C.

- running the very first instructions after boot
- saving and restoring registers when switching processes (context switch)
- interrupt entry points

## Why there is still so much C

- **History**: C was created in the 1970s **to build Unix**. C and operating systems grew up together.
- **Close to the hardware**: you can handle memory directly with pointers, and it needs no runtime or GC.
- **Compatibility**: almost every CPU has a C compiler, and the contracts between OS parts (ABI, system call interface) are in practice C-style.

## Rust is growing these days

In C, people manage memory by hand, so security bugs like buffer overflows and use-after-free are common.
That's why Linux and Windows are gradually adopting **Rust**, which is about as fast as C and has the compiler guarantee memory safety.

# Summary

- The **C standard library** is a set of functions and macros defined by ISO C. `EOF` (`<stdio.h>`) is one of them.
- **Java** uses its own standard library. But the JVM is written in C/C++, so underneath it runs on the C runtime.
- The **EOF convention** of signaling the end with `-1` and reading into an `int` is something Java inherited from C.
- **OS kernels** are mainly written in C, along with assembly, C++ and Rust. What the CPU runs is machine code, whatever the language.

Seen as layers:

```
Java code → Java standard library → JVM (C/C++) → C standard library → OS kernel (C + assembly + more) → machine code → CPU
```

# Saying it out loud

> The C standard library is a set of functions and macros defined by the ISO C standard. `EOF` is one of them; it is a negative integer returned by input functions like `getchar()` when there is no more data.

> Java does not use the C standard library directly, but the JVM itself is written in C and C++, so Java programs ultimately run on top of the C runtime and the operating system.

> Most operating system kernels are mainly written in C, along with assembly for low-level tasks, and Rust is increasingly being adopted for memory safety.
