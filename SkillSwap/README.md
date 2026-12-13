# SkillSwap — Student Skill Exchange Platform

SkillSwap is a Java 17 / Spring Boot / Thymeleaf / MySQL web application for students to exchange skills without money.

## Features
- Responsive landing page and member registration/login (BCrypt password hashing).
- Skill marketplace with keyword search and skill category, level and learning-mode details.
- Publish a skill you can teach and describe what you want to learn in return.
- Send learning requests with an optional introduction message.
- Offer owners can accept or decline incoming requests.
- Prevents requesting your own offer and prevents duplicate requests for the same offer.
- Learner profile with headline, location/campus, interests, offered skills and learning goals.
- Dashboard showing community counts, personal offers and incoming/outgoing requests.
- MySQL persistence; Hibernate creates/updates application tables.
- Dockerfile and Render Blueprint for deployment.

## Deploy to Render (important)

The repository root must contain `render.yaml`, `Dockerfile`, `Dockerfile.mysql`, `pom.xml`, and `src/`.

1. Push the **contents** of this `SkillSwap` folder to the root of your GitHub repository (not inside another nested `SkillSwap/SkillSwap` folder).
2. In Render, choose **New → Blueprint**, connect that repository, and select the branch containing `render.yaml` (usually `main`).
3. Review the Blueprint resources and costs before confirming. The Blueprint creates:
   - `skillswap`: the public Java web service (free plan).
   - `skillswap-mysql`: a private MySQL 8 service with a 10 GB persistent disk. Render's self-hosted MySQL setup requires a paid private-service plan and persistent storage; it is not a free MySQL database.
4. Wait for the MySQL service to become reachable. The Java Docker container waits for the MySQL TCP port before starting Spring Boot.
5. Wait for the Java service to finish building and become **Live**. Open its `onrender.com` URL.
6. Register a new account and test publishing an offer, discovering offers, sending a request and accepting/declining a request.

The Blueprint wires database host, database name, username and generated password between the two Render services. Do not manually paste passwords into GitHub. Do not delete the MySQL service or its persistent disk after creating it, or stored records may be lost.

## Run locally on Windows

Requirements: JDK 17+ and MySQL 8+.

1. Start MySQL and create the database `skillswap`.
2. Set these environment variables in the terminal (replace the password):

```powershell
$env:DB_HOST="localhost"
$env:DB_PORT="3306"
$env:DB_NAME="skillswap"
$env:DB_USERNAME="root"
$env:DB_PASSWORD="your_mysql_password"
$env:DB_USE_SSL="false"
```

3. Open a terminal in the folder containing `pom.xml` and run:

```powershell
mvn spring-boot:run
```

4. Open `http://localhost:8080`.

In IntelliJ IDEA, open the folder containing `pom.xml`, allow Maven to import dependencies, then run `SkillSwapApplication`.

## Database and configuration

- `DB_HOST`, `DB_PORT`, `DB_NAME`, `DB_USERNAME`, `DB_PASSWORD` configure MySQL.
- `PORT` is supplied by Render; locally the app defaults to port 8080.
- `spring.jpa.hibernate.ddl-auto=update` creates/updates tables automatically. For production systems, use managed schema migrations and backups.
- The application uses MySQL, not PostgreSQL.

## Project structure

```text
SkillSwap/
├── Dockerfile
├── Dockerfile.mysql
├── render.yaml
├── pom.xml
└── src/main/
    ├── java/com/skillswap/
    │   ├── SkillSwapApplication.java
    │   ├── config/SecurityConfig.java
    │   ├── controller/WebController.java
    │   ├── model/
    │   ├── repo/
    │   └── service/
    └── resources/
        ├── application.properties
        ├── static/css/style.css
        └── templates/
```

## Troubleshooting

- **`render.yaml` not found:** it must be at the root of the GitHub branch selected in Render, beside `pom.xml` and `Dockerfile`.
- **Communications link failure:** confirm both Render services are in the same workspace and region, the MySQL service is Live, and the web service has the generated `DB_HOST`, `DB_USERNAME`, and `DB_PASSWORD` references from the Blueprint. Redeploy the web service after correcting environment variables.
- **MySQL startup:** the web container waits up to 9 minutes for the private MySQL port. If it times out, inspect the MySQL service logs first.
- **Build errors:** inspect Render build logs; the Docker build runs Maven with Java 17.
- **Java version:** the build and runtime images use Java 17.

## Project explanation

A student registers and logs in, publishes a skill offer, and explores other students' offers. A learner can send a request to an offer owner. The owner can accept or decline it from the dashboard. Profiles describe interests and learning goals. The application stores users, skill offers and learning requests in MySQL.
