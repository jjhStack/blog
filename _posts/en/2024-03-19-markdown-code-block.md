---
title: "[Markdown] Code blocks"
date: 2024-03-19 16:21:00 +09:00
description: "How to set the language of a code block, and the languages you can use"
categories: [ETC, Markdown]
tags: [Markdown]
render_with_liquid: false
---

In Markdown you can make a code block with ```. <br>
Written that way, it looks like this.

````markdown
```
git commit --amend
```
````

> When the commit exists only locally

```
git commit --amend
```

To say which language the code block is written in,
put the language name right after the opening ```. These are the languages you can use.

|Language|Markdown|
|------|---|
|Bash|bash|
|C#|cs|
|C++|cpp|
|CSS|css|
|Diff|diff|
|HTML, XML|html|
|HTTP|http|
|Ini|ini|
|JSON|json|
|Java|java|
|JavaScript|javascript|
|PHP|php|
|Perl|perl|
|Python|python|
|Ruby|ruby|
|SQL|sql|

For example, with `bash`:

````markdown
```bash
git commit --amend
```
````

> When the commit exists only locally

```bash
git commit --amend
```
