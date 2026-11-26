# RentEase - Property Rental Marketplace

Advanced Java Programming (AJP) project, 5th semester B.Tech CSE.

## Technologies
- Java 21, Spring Boot 3.5.4 (Spring MVC)
- Spring JDBC (JdbcTemplate)
- JSP + JSTL, Bootstrap 5
- MySQL, Maven

## How to run
1. Install JDK 21, Maven and MySQL.
2. Run `database.sql` in MySQL. It creates `rentease_db`, the 7 tables and some sample data.
3. Open `src/main/resources/application.properties` and put your own MySQL username and password.
4. Run `mvn spring-boot:run` (or run `RentEaseApplication` from Eclipse).
5. Open http://localhost:8091/

## Sample logins
- Owner: sandesh@example.com (password 1234)
- Renter: sanvi@example.com (password 1234)
- Admin: admin@rentease.com (password admin123)

If you already created the database before, you only need to add the admin user:
`INSERT INTO users (full_name, email, phone, password, role) VALUES ('Admin', 'admin@rentease.com', '9000000000', 'admin123', 'ADMIN');`
The tables did not change.

## Flow of the application
1. Renter opens **View Details** of a property and sends a booking request (move-in and move-out date).
2. Owner opens **Booking Requests** and approves or rejects it. Approving marks the property as BOOKED.
3. Owner clicks **Create Lease Agreement** for the approved booking.
4. Renter opens **Lease Agreements** and accepts (ACTIVE) or declines it.
5. Owner can **Terminate** an active lease, the property becomes AVAILABLE again.
6. Renter and owner talk in **Messages**. Owner replies from the Messages page.
7. Admin can see all users, hide or show properties and view all bookings.

## Project structure
- `controller` - request handling and session / role checks
- `dao` - database queries using JdbcTemplate
- `model` - plain java classes
- `src/main/webapp/WEB-INF/views` - JSP pages
