---
title: "[Node.js] code ECONNRESET"
date: 2023-11-06 13:42:00 +09:00
error: "npm ERR! code ECONNRESET"
categories: [Node.js, error]
tags: [Node.js, npm, error]
render_with_liquid: false
---

# Problem

An error while creating a React project with npx create-react-app

![error](/assets/img/post/202311/2023-11-06-node-js-code-ECONNRESET-01.png)

```bash
Installing packages. This might take a couple of minutes. 
Installing react, react-dom, and react-scripts with cra-template...

npm ERR! code ECONNRESET
npm ERR! syscall read
npm ERR! errno ECONNRESET
npm ERR! network Invalid response body while trying to fetch https://registry.npmjs.org/@babel%2Fpreset-env: read ECONNRESET
npm ERR! network This is a problem related to network connectivity.
npm ERR! network In most cases you are behind a proxy or have bad network settings.
npm ERR! network
npm ERR! network If you are behind a proxy, please make sure that the
npm ERR! network 'proxy' config is set properly.  See: 'npm help config'  
npm ERR! A complete log of this run can be found in: C:\Users\hncis\AppData\Local\npm-cache\_logs\2023-11-03T01_14_36_234Z-debug-0.log  Aborting installation.   
npm install --no-audit --save --save-exact --loglevel error react react-dom react-scripts cra-template has failed.
```

# Cause
I had upgraded Node.js to the latest version with nvm. Node.js was up to date, but npm was not, and that caused the error.

# Fix
Update npm to the latest version.

```bash
npm i -g npm@latest 
```

# Result

```bash
npx create-react-app frontend2 
```

![error](/assets/img/post/202311/2023-11-06-node-js-code-ECONNRESET-02.png)

It builds without a single error!
