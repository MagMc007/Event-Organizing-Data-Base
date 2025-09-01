# Event Organizing Database 

## Purpose

The purpose of this project is to design and implement a database system for managing events, venues, people, registrations, and payments. The system provides a foundation for an event management platform where:

- Organizers can create and manage events.  
- Attendees can register for and pay for events.  
- Venues can host multiple events without time conflicts.  
- Payments, cancellations, and refunds can be tracked.  

This database demonstrates the use of SQL schema design, constraints, indexes, views, and triggers to enforce business logic and support meaningful queries.



## Scope

The database is designed to handle:

- People: organizers and attendees.  
- Venues: locations where events take place, each with a capacity limit.  
- Events: activities scheduled at venues by organizers.  
- Registrations: links between attendees and events.  
- Payments: records of ticket payments for registrations.  
- Cancelled registrations: logs for deleted or refunded payments.  

The scope also includes:

- Constraints to ensure data integrity.  
- Triggers to enforce real-world rules like preventing double booking of venues and exceeding capacity.  
- Views to simplify reporting and querying.  
- Sample queries that demonstrate analysis and reporting.  



## Entities and Relationships

1. **People**  
   - Represents both organizers and attendees.  
   - Attributes: first name, last name, email, phone, role.  
   - One person can organize many events, and also register for many events as an attendee.  

2. **Venue**  
   - Represents event locations.  
   - Attributes: name, capacity, location.  
   - One venue can host many events.  

3. **Events**  
   - Represents scheduled activities.  
   - Attributes: title, date, start/end times.  
   - Each event is organized by one organizer and hosted in one venue.  
   - Events are linked to many registrations.  

4. **Registrations**  
   - Represents attendees signing up for events.  
   - Each registration links one person to one event.  
   - A person cannot register twice for the same event.  

5. **Payments**  
   - Represents ticket payments for registrations.  
   - Attributes: amount, status (pending, completed, refunded).  
   - Linked to a registration.  

6. **Cancelled Registrations**  
   - Logs cancellations and refunds.  
   - Contains the payment, user, and event references when a payment is deleted.  



## Entity Relationship Diagram

![ERD](ERD.png)

---


## Optimizations

To improve performance and enforce business rules, the following design choices were made:

- **Indexes**  
  - On `people` names for faster lookups.  
  - On `events` for venue/organizer queries.  
  - On `registrations` to quickly find who is registered for what.  
  - On `payments` to support filtering by status or amount.  

- **Constraints**  
  - `CHECK` constraints on roles, payment status, and nonzero payment amounts.  
  - `UNIQUE` constraint to prevent duplicate registrations.  
  - Foreign keys with `ON DELETE CASCADE` to maintain referential integrity.  

- **Views**  
  - `upcoming_events` for events not yet started.  
  - `event_payment_review` for income per event.  
  - `people_payment_status` to summarize payment states by person.  
  - `view_people_in_event` to show participants by event.  

- **Triggers**  
  - `limit_capacity`: prevents exceeding a venue’s capacity.  
  - `cancelled_logs`: logs cancellations automatically.  
  - `check_overlap`: prevents scheduling conflicts at the same venue.  



## Limitations

- Payment system is simplified (e.g., assumes single payment per registration, no partial payments).  
- Attendees cannot transfer registrations between events.  
- Venue capacity is enforced at the payment stage, not at registration.  
- No support for recurring or multi-day events.  
- Time is stored in basic `NUMERIC` fields instead of a richer `DATETIME` type.  


## Sample Queries

The database supports a wide range of queries, including:

- **Basic Queries**  
  - List all people and their roles.  
  - Show all upcoming events.  

- **Joins**  
  - Match events with their venues.  
  - Show who registered for which events.  

- **Aggregations**  
  - Count number of registrations per event.  
  - Calculate average ticket price per event.  

- **Advanced Queries**  
  - Find events with no registrations.  
  - Show the top 3 events by total income.  
  - Summarize payment status by person.  

These queries demonstrate the practical use of the schema for analysis and reporting.  



## Conclusion

This project showcases my skill of designinig a complete event management system using SQL. It highlights how **tables, indexes, constraints, views, and triggers** can be combined to enforce business rules and support efficient queries. The design balances clarity with complexity.


---

