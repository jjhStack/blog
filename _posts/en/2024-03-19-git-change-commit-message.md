---
title: "[Git] How to change a commit message"
date: 2024-03-19 15:00:00 +09:00
description: "How to fix the message of a commit you already made, before you push"
categories: [Version Control]
tags: [Git]
render_with_liquid: false
---

![error](/assets/img/post/202403/git-change-commit-message-01.png)

# Before you push
> When the commit exists only locally

```bash
git commit --amend
```

This command changes the message of the most recent commit.
It opens a text editor where you can type the new commit message.

![error](/assets/img/post/202403/git-change-commit-message-02.png)

![error](/assets/img/post/202403/git-change-commit-message-03.png)

You can see that the commit history has changed.
