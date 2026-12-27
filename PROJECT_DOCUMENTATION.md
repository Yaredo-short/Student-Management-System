# Hidase Lideta Secondary School Digital Portal
## Project and Technical Documentation

**Project:** Hidase Lideta Secondary School Student Management System  
**Maintainer / project presenter:** Yared Tilaye  
**Deployment:** Render  
**Database and backend services:** Supabase  
**Interface identity:** Hidase Lideta navy blue and gold  
**Documentation status:** Prepared from the current application source and database structure. Items marked as planned or requiring verification are not represented as completed tests.

---

## 1. Project overview

The Hidase Lideta Digital Portal is a web-based school information system intended to support the daily academic and administrative work of Hidase Lideta Secondary School. It provides separate access experiences for school administrators, vice directors, teachers, students, and parents.

The system centralizes student and class information, attendance, academic marks, online examinations, result publication, and parent access. It is designed for desktop and mobile browsers.

## 2. Main objectives

- Keep school information in a shared database rather than relying on one computer.
- Give each user role access only to the functions and records it is permitted to use.
- Help teachers manage assigned classes, attendance, marks, and examinations.
- Let students view their own academic information and available examinations.
- Give parents access to linked children's published academic information.
- Support school-level reporting and export workflows.
- Provide a responsive, school-branded interface for phones and computers.

## 3. User roles

| Role | Main purpose |
|---|---|
| Administrator | Manages school records, users, classes, permissions, and school-wide settings. |
| Vice Director | Uses the school-management and academic oversight functions assigned to this role. |
| Teacher | Works with assigned classes, attendance, marks, and examinations. |
| Student | Views personal academic information, attendance, and examinations available to the student's class. |
| Parent | Uses a parent account to view information for linked children. |

Actual access is enforced by application role checks and database permissions. The interface hiding a button is not treated as the security boundary; database policies and protected database functions must enforce access as well.

## 4. Technology architecture

### Frontend
- HTML provides the page structure.
- CSS provides the responsive layout and Hidase Lideta visual identity.
- JavaScript controls navigation, forms, dashboards, and data operations.
- The current application is delivered as a browser-based web interface.

### Backend and data
- Supabase provides PostgreSQL database services and authentication for staff accounts.
- Supabase Row Level Security (RLS) policies restrict direct table access.
- Database functions provide controlled workflows for student and parent portal access, examination actions, and staff operations.
- Passwords for student and parent portal accounts are stored as password hashes, not as readable passwords.

### Hosting
- Render hosts the web application and deploys updates from the GitHub repository.
- GitHub stores the source code and project documentation.

### Supporting browser libraries
The application references browser libraries for spreadsheet processing, PDF text extraction, OCR fallback, and Word document reading. Imported examination papers must be reviewed by a teacher before publication because scanned documents and unusual layouts can produce extraction errors.

## 5. Main data entities

| Entity | Purpose |
|---|---|
| profiles | Staff identity and application role information. |
| students | Student identity, student code, class link, active status, sex, and age fields. |
| classes | Grade, section, academic year, and program information. |
| teacher_class_assignments | Links teachers to the classes they are assigned to manage. |
| attendance_records | Student attendance by date and status. |
| student_marks | Semester marks and weighted totals for the standard module structure. |
| cte_module_marks | Module-level marks for program-specific module structures. |
| cte_module_weights | Module weight definitions used for weighted calculations. |
| exams | Examination details, schedule, status, class, and result-release setting. |
| exam_questions | Examination questions, options, correct answers, and points. |
| exam_attempts | A student's examination attempt and submission status. |
| exam_answers | Answers submitted during an examination attempt. |
| parent_accounts | Parent login identity and password hash. |
| parent_student_links | Links a parent account to the relevant student records. |
| parent_notifications | Messages and notifications for parent accounts. |

## 6. Main workflows

### Student and class management
School staff manage student records and connect each student to a class. Teachers' class assignments determine which class records they may manage.

### Attendance
Authorized staff record attendance. Attendance records are stored in Supabase and are retrieved for school dashboards and student/parent views according to the applicable permissions.

### Academic marks
Teachers enter marks for the classes they are assigned to. The application retrieves and saves mark records in Supabase. Weighted totals depend on the configured module weights. Incomplete module results should remain pending rather than being treated as a completed total. The Examination Result Analysis page also generates transparent, rule-based performance insights from aggregate statistics (for example, the completed-results average, results below 50%, pending marks, and missing registration sex values). These are decision-support rules, not a live generative-AI prediction.

### Online examinations
The current examination workflow is designed around multiple-choice questions with four choices labelled A, B, C, and D. Staff can prepare an examination, add questions manually or import a paper for review, set the schedule, and publish it. Students can start an examination only when it is published, assigned to their class, and within its scheduled availability.

The teacher or administrator controls whether the score is released after submission. When results are hidden, the student should not receive the score through the student examination list.

### Examination result reporting
Authorized teachers and administrators can open the examination results report for an examination they are permitted to manage. The report is intended to show student attempt status and scores for that class.

### Parent access
A parent account is linked to one or more student records. The parent portal verifies the supplied phone number and password before returning linked children's information.

## 7. Security and privacy

The system handles personal student records and must be operated with care.

- Staff authentication uses Supabase Auth.
- Student and parent portal credentials are verified by protected database functions.
- Student and parent passwords are stored as password hashes.
- Student and parent login functions apply a temporary lock after repeated failed password attempts.
- RLS is enabled on the protected public tables.
- Direct table policies distinguish administrators, assigned teachers, and permitted record owners.
- Examination functions verify the student identity, class assignment, examination schedule, and attempt ownership before allowing exam actions.
- Examination scores are returned to students only when the result-release setting allows it.
- Public portal functions are intentionally callable for the login workflows, but they must continue to validate credentials and limit failed attempts.
- Never place a Supabase service-role key, database password, or other server secret in browser code.

Only collect and export the information needed for a school task. Do not share student lists, passwords, or private academic records with unauthorized people.

## 8. Interface and accessibility

The application uses the school's navy-blue and gold identity, school logo and motto, and a responsive layout. The mobile dashboard includes a compact navigation control. Forms should remain usable on narrow screens, and keyboard focus should remain visible.

The visual refresh is intended to improve consistency and clarity without changing student records or the database structure.

## 9. Testing and verification

A responsible release process should include the following checks using dedicated test accounts and test records:

1. Administrator can access only administrator functions.
2. Vice Director sees only the oversight functions assigned to the role.
3. A teacher can manage assigned classes but cannot change another teacher's class records.
4. A student can view only their own records and class examinations.
5. A parent can view only linked children.
6. Attendance and marks remain saved after logout and login from another device.
7. Incomplete marks do not display a false completed weighted total.
8. An unpublished or out-of-schedule examination cannot be started by a student.
9. A submitted score stays hidden until the teacher or administrator releases it.
10. PDF/Word imports are reviewed and corrected before publication.
11. Mobile navigation and forms work at phone width.
12. PDF and spreadsheet exports contain the correct selected scope.

**Verification note:** Source-code and database checks have been performed during maintenance. A complete interactive end-to-end test of all five roles still requires isolated test accounts and controlled test records. Do not claim that every workflow has passed until those tests have been completed.

## 10. AI-assisted development and project ownership

AI tools may be used as development assistants for code review, debugging, interface refinement, documentation, and test planning. The project requirements, school workflows, acceptance decisions, and final verification must remain under the project maintainer's responsibility.

For an academic presentation, describe accurately which parts were AI-assisted, which requirements you defined, what you reviewed or changed, and how you verified the final system. Follow the examiner's rules for AI-use disclosure.

## 11. Suggested examiner questions

**What problem does the system solve?**  
It reduces fragmented school record handling by bringing student, class, attendance, marks, examination, and parent information into one role-based web portal.

**Why use Supabase?**  
It provides a managed PostgreSQL database, authentication, row-level security, and database functions that support controlled access to school records.

**How are teachers restricted to their classes?**  
Teacher-to-class assignments are checked by database policies and protected functions before staff operations are allowed.

**How does the online examination work?**  
A staff member prepares and schedules an examination, publishes it, and students in the assigned class take it during the allowed time. The system records answers and calculates the score. Result visibility is controlled by staff.

**How do you protect student information?**  
The system uses role checks, database-level access controls, protected portal functions, password hashing, and ownership/class checks. The school must also protect staff credentials and use test accounts for demonstrations.

**What would you improve next?**  
Complete role-by-role acceptance testing, add automated regression tests, strengthen operational monitoring and backup procedures, and extend bilingual support where the school requires it.

---

## 12. Maintenance checklist

- Review Supabase security and performance advisories regularly.
- Confirm that every exposed table has RLS enabled and appropriate policies or intentionally restricted grants.
- Review database function permissions before changing them.
- Keep browser libraries and dependencies updated and tested.
- Test changes with non-production accounts before using real student records.
- Verify Render deployment status after every release.
- Keep this documentation aligned with the actual deployed application.
