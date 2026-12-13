# SkillSwap – Student Skill Exchange Platform

Java 17, Spring Boot 3.4.5, Thymeleaf, Spring Security, Spring Data JPA and MySQL 8.

## Features
- Student registration and login with BCrypt password hashing
- Skill marketplace with keyword/category/level/mode filters
- Publish skills to teach and skills you want to learn
- Send learning requests and accept/decline incoming requests
- Personal dashboard and editable learner profile
- Persistent MySQL storage

## Render deployment
1. Extract this ZIP. The files `render.yaml`, `pom.xml`, and `Dockerfile` must be at the repository root.
2. Replace the contents of your GitHub repository's `main` branch with the CONTENTS of this folder (not the containing folder).
3. Confirm `render.yaml` appears on the repository's main page.
4. In Render, create a Blueprint from that repository and branch `main`.
5. The Blueprint defines a private MySQL service (`skillswap-mysql`) and a public web service (`skillswap`). Both are in Singapore. The MySQL service uses a persistent disk and a Starter plan; this is not free. Check Render pricing before confirming creation.
6. Wait for `skillswap-mysql` to become Live, then the web service will connect to `skillswap-mysql:3306` over Render's private network.
7. Open the public `onrender.com` URL shown by the web service.

## Important
- A ZIP cannot create a database inside an already-existing Render service by itself. The MySQL service must actually be created and running by the Blueprint.
- If you already created a separate MySQL service, do not create a duplicate blindly. Check that its service name is `skillswap-mysql`, it is in Singapore, and it is Live.
- Never commit database passwords to GitHub. Render generates the MySQL passwords and passes the app user credentials to the web service.
- The first deploy can take several minutes while Maven builds and MySQL initializes.

## Local run
Requires JDK 17+ and MySQL 8+. Create database `skillswap`, then set `DB_HOST=localhost`, `DB_PORT=3306`, `DB_NAME=skillswap`, `DB_USERNAME` and `DB_PASSWORD`. Run `mvn spring-boot:run`, then open `http://localhost:8080`.
