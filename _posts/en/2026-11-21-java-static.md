---
title: "[Java] The static keyword"
date: 2026-11-21 12:55:00 +01:00
description: "static is not about execution order; it means 'belongs to the class'. Static variables, methods and blocks, and when a class is initialized"
categories: [Java]
tags: [Java]
render_with_liquid: false
---

"static runs first when the program runs" is only half right.
`static` does not decide execution order. It means **the member belongs to the class, not to an object**.
The only things that run first are static blocks and static field initializers, and even those run **only once, when the class is first used**.

# Where static goes

|Kind|Example|Meaning|Runs automatically?|
|---|---|---|---|
|static variable|`static int count;`|one per class, shared by all objects|no; only its initial value is assigned during class initialization|
|static method|`static int add(int a, int b)`|called as `ClassName.method()` without an object|no; it runs when called|
|static block|`static { ... }`|code to run during class initialization|yes, once, during class initialization|
|static nested class|`static class Node {}`|an inner class you can create without an outer object|not applicable|

`main` is just a static method too. The only difference is that the JVM calls it as the entry point.

# Compared with instance members

```java
class Counter {
    static int total = 0; // one per class: shared by all objects
    int mine = 0;         // one per object

    Counter() {
        total++;
        mine++;
    }
}

new Counter();
new Counter();
new Counter();
// Counter.total == 3, each object's mine == 1
```

A static method has no `this`. So inside a static method you can't use an instance variable (`mine`) or an instance method directly, without an object.

# When does class initialization happen

Class initialization (assigning static fields and running static blocks) does not happen for every class when the program starts.
It happens **once, the moment the class is first used**.

- the first time an object is created (`new A()`)
- the first time a static method is called (`A.foo()`, including `main` at startup)
- the first time a static variable is read or written (`A.x`). A compile-time constant like `static final int MAX = 10;` does not trigger initialization when read

```java
class A {
    static { System.out.println("A initialized"); }
    static void hello() { System.out.println("hello"); }
}

public class Main {
    static { System.out.println("Main initialized"); }

    public static void main(String[] args) {
        System.out.println("main starts");
        A.hello();
        A.hello();
    }
}
```

```
Main initialized   ← Main is initialized first, to call main
main starts
A initialized      ← the moment A is first used, only once
hello
hello              ← the static block does not run again on the second call
```

As layers:

```
program starts
  └─ JVM: initialize Main (static fields → static blocks, in source order, once)
  └─ JVM: call Main.main()
        └─ first use of A → initialize A (once)
        └─ run A.hello() (every call)
```

That is also why, in the HackerRank static initializer block problem, the static block that reads input ran before `main`.

[[hackerrank-java-static-initializer-block]]

[[https://docs.oracle.com/javase/tutorial/java/javaOO/classvars.html]]

[[https://docs.oracle.com/javase/specs/jls/se17/html/jls-12.html#jls-12.4.1]]

# Summary

- `static` means "belongs to the class". Use it as `ClassName.member` without an object.
- A static variable exists once per class and is shared by all objects.
- A static method does not run by itself; it runs when called. `main` is just a static method the JVM calls.
- What runs automatically is static field initialization and static blocks: once, in source order, when the class is first used.
- A static method has no `this`, so it can't use instance members directly.

# Saying it out loud

> The `static` keyword means a member belongs to the class itself, not to any instance. You can use it without creating an object.

> Static initializer blocks run only once, when the class is first initialized. That happens before `main` for the starting class, but other classes are initialized only when they are first used.
