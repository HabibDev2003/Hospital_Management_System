# Hospital_Management_System

# Hospital to make hospital operations more organized, efficient, and easier to manage by replacing manual record-keeping with a computerized solution.

## 2. Project Objectives

- Develop a computerized Hospital Management System.
- Manage hospital information in an organized way.
- Reduce manual paperwork and record-keeping.
- Improve the management of patient and doctor information.
- Design and implement a structured database.
- Provide an organized system for hospital operations.
- Apply software engineering concepts in a real-world project.

## 3. Main Project Modules

The project includes the following planned modules:

1. Patient Management
2. Doctor Management
3. Department Management
4. Appointment Management
5. Medicine Management
6. Prescription Management
7. Payment Management

## 4. Project Folder Structure

The project is organized into the following folders:

```text
Hospital_Management_System/
│
├── backend/
│   │
│   ├── pom.xml
│   │
│   ├── mvnw
│   ├── mvnw.cmd
│   │
│   └── src/
│       ├── main/
│       │   │
│       │   ├── java/
│       │   │   └── hospital_management/
│       │   │       │
│       │   │       ├── HospitalManagementApplication.java
│       │   │       ├── PatientController.java
│       │   │       ├── DoctorController.java
│       │   │       ├── DepartmentController.java
│       │   │       ├── AppointmentController.java
│       │   │       ├── PrescriptionController.java
│       │   │       ├── PrescriptionMedicineController.java
│       │   │       ├── MedicineController.java
│       │   │       ├── PaymentController.java
│       │   │       ├── ExpenseController.java
│       │   │       ├── UserController.java
│       │   │       ├── AuthController.java
│       │   │       └── OracleConnectionTest.java
│       │   │
│       │   └── resources/
│       │       │
│       │       ├── application.properties
│       │       │
│       │       └── static/
│       │           ├── index.html
│       │           ├── style.css
│       │           └── script.js
│       │
│       └── test/
│
├── database/
│   └── hospital_management_system.sql
│
└── frontend/
    ├── index.html
    └── script.js
```

## 5. Project Documentation

All important project documents are stored in the `docs` folder.

### Requirements Documents

The project requirements are available in the following folder:

[View Requirements Documents](docs/Requirements/)

### Entity Relationship Diagram (ERD)

The ERD documents are available in:

[View ERD Documents](docs/diagrams/)

### ERD Preview

The following diagram represents the database structure and relationships of the Hospital Management System.

![Hospital Management System ERD](docs/diagrams/ERD.png)

## 6. Team Responsibilities

The project is developed by a team of four members.

| Team Role          | Responsibilities                                |
| ------------------ | ----------------------------------------------- |
| Project Admin      | Project coordination and GitHub management      |
| Frontend Developer | User interface development                      |
| Backend Developer  | Backend logic and application functionality     |
| Database Developer | Database design, tables, and SQL implementation |

Each member is responsible for their assigned tasks and must collaborate with the other team members.

## 7. Technologies and Tools

The following tools and technologies are used for project development:

- **Visual Studio Code:** Code editor and development environment.
- **Git:** Version control system.
- **GitHub:** Source code hosting and team collaboration.
- **Oracle Database 19c:** Database management system.

Additional technologies will be added as development progresses.

## 8. Getting Started

---

cd Hospital_Management_System

cd backend

***The following commands  are for running the spring boot backend:***

$env:Path += ";C:\Windows\System32;C:\Windows\System32\WindowsPowerShell\v1.0"

$env:ORACLE_PASSWORD = "allah"

.\mvnw.cmd spring-boot:run

For an existing Oracle database created before role-based access was added, run
[`database/role_based_access_migration.sql`](database/role_based_access_migration.sql)
once in SQL Developer, connected to the same schema used by the backend. Fresh
databases created from `database/hospital_management_system.sql` do not need
this migration.

***The following is the commnad by which we can run the project:***

Start-Process "http://localhost:8080"

***Checking the JASON file***

curl.exe -X GET http://localhost:8080/api/patients

***To show all the commits we did:***

without Numbers:

git --no-pager log --oneline

*with nuumbers:*

git rev-list --count origin/main

---

Follow these steps to get a local copy of the project.

### Step 1: Clone the Repository

```bash
git clone https://github.com/HabibDev2003/Hospital_Management_System.git
```

### Step 2: Open the Project Folder

```bash
cd Hospital_Management_System
```

### Step 3: Open in Visual Studio Code

```bash
code .
```

### Step 4: Switch to Your Assigned Branch

Frontend Developer:

```bash
git switch frontend
```

Backend Developer:

```bash
git switch backend
```

Database Developer:

```bash
git switch database
```

## 9. GitHub Collaboration Workflow

All team members must follow the same GitHub workflow when working on the project.

### Upload Your Changes

After completing your work, run:

```bash
git add .
git commit -m "Describe your changes"
git push
```

### Create a Pull Request

1. Open the project repository on GitHub.
2. Select Pull Requests.
3. Click New Pull Request.
4. Select your working branch.
5. Select `main` as the base branch.
6. Create the Pull Request for review.

### Get the Latest Updates

To receive the latest approved project changes:

```bash
git switch main
git pull origin main
```

Then switch back to your assigned branch.

### Important Team Rules

- Do not work directly on the `main` branch.
- Each member must work on their assigned branch.
- Commit and push your work regularly.
- Create Pull Requests before merging into `main`.
- Do not overwrite another member's work.
- Use GitHub Issues to manage assigned tasks.
- Use GitHub Discussions for team announcements and general communication.
- Keep project documentation organized inside the `docs` folder.

## 10. Project Development Status

**Current Status:** Initial Project Setup and Development

The repository currently contains the project structure, requirements documents, and Entity Relationship Diagram.

Development of the frontend, backend, and database components will continue as the project progresses.

## 11. GitHub Repository

**Project Name:** Hospital Management System

**Repository Owner:** HabibDev2003

**Repository URL:**

https://github.com/HabibDev2003/Hospital_Management_System

---

## 12. Acknowledgment

This project is developed as part of our university software engineering coursework.

We appreciate the contribution, cooperation, and teamwork of all project members.

**Hospital Management System — Team Project**
