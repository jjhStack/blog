---
title: "[Spring Error] Failed to configure a DataSource: 'url' attribute is not specified and no embedded datasource could be configured."
date: 2024-03-24 16:42:00 +09:00
error: "Failed to configure a DataSource: 'url' attribute is not specified and no embedded datasource could be configured."
categories: [Spring, error]
tags: [Spring, error]
render_with_liquid: false
---

# Problem

An error on the first run of a new Spring Boot app

![error](/assets/img/post/202403/2024-03-24-speing-error-data-source-01.png)

```java
***************************
APPLICATION FAILED TO START
***************************

Description:

Failed to configure a DataSource: 'url' attribute is not specified and no embedded datasource could be configured.

Reason: Failed to determine a suitable driver class


Action:

Consider the following:
	If you want an embedded database (H2, HSQL or Derby), please put it on the classpath.
	If you have database settings to be loaded from a particular profile you may need to activate it (no profiles are currently active).


Process finished with exit code 0
```

# Cause
The information needed to connect to the database is missing or wrong.
If you run a freshly created Spring Boot project without changing anything, you get this error.

# Fix
Set the DB connection details in application.properties.

```java
spring.datasource.url=jdbc:mysql://localhost:3306/[schema name]
spring.datasource.username=[DB user id]
spring.datasource.password=[DB password]
spring.datasource.driver-class-name=com.mysql.jdbc.Driver
```

# Result

![error](/assets/img/post/202403/2024-03-24-speing-error-data-source-02.png)

The Whitelabel Error Page shows up because there is no controller yet, so you get the 404 page.
