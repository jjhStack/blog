---
title: "[Node.js] errno -4077 all connections to the npm registry"
date: 2023-11-06 13:23:00 +09:00
error: "npm notice Beginning October 4, 2021, all connections to the npm registry - including for package installation - must use TLS 1.2 or higher."
categories: [Node.js, error]
tags: [Node.js, npm, error]
render_with_liquid: false
---

```bash
npm install mongoose --save
```
I got an error while installing Mongoose.

![error](/assets/img/post/202311/2023-11-06-node-js-error-01.png)

When an error happens, the terminal usually tells you where it comes from.
> npm notice Beginning October 4, 2021, all connections to the npm registry - including for package installation - must use TLS 1.2 or higher.

Even at a glance, it seems to ask for a newer version of something.

More precisely: since October 4, 2021, every connection to the npm website and the npm registry, including package installs, must use TLS 1.2 or higher.


![error](/assets/img/post/202311/2023-11-06-node-js-error-02.png)

In VS Code you can Ctrl+click the link to open the details.


![error](/assets/img/post/202311/2023-11-06-node-js-error-03.png)

![error](/assets/img/post/202311/2023-11-06-node-js-error-04.png)

That's what it says.

The page also gives the fix.


![error](/assets/img/post/202311/2023-11-06-node-js-error-05.png)

Let's try it.


![error](/assets/img/post/202311/2023-11-06-node-js-error-06.png)
It says something was added. Did that fix it?

Let's install Mongoose again.

![error](/assets/img/post/202311/2023-11-06-node-js-error-07.png)

Fixed!
