-- ******************** INSERTOINS *****************************
-- available venues
INSERT INTO "venue" ("name", "capacity", "location") VALUES
('Grand Hall', 200, 'Addis Ababa'),
('Conference Center', 150, 'Bole'),
('Open Arena', 500, 'Meskel Square'),
('Expo Center', 300, 'Piassa'),
('City Auditorium', 250, 'Merkato'),
('Tech Park Hall', 100, 'Bole'),
('Culture Hall', 180, 'Addis Ababa'),
('Stadium East', 800, 'Stadium'),
('Stadium West', 750, 'Stadium'),
('River Side Hall', 120, 'Gullele'),
('Mountain View Arena', 350, 'Entoto'),
('Unity Hall', 200, 'Addis Ketema'),
('Innovation Hub', 150, 'Bole'),
('Art Center', 100, 'Kazanchis'),
('Music Dome', 400, 'Meskel Square');

-- event organizers
INSERT INTO "people" ("first_name", "last_name", "email", "phone", "role") VALUES
('Selam', 'Bekele', 'selam@example.com', 911234501, 'organizer'),
('Dawit', 'Abebe', 'dawit@example.com', 911234502, 'organizer'),
('Sara', 'Tekle', 'sara@example.com', 911234503, 'organizer'),
('Daniel', 'Meles', 'daniel@example.com', 911234504, 'organizer'),
('Mariam', 'Hailu', 'mariam@example.com', 911234505, 'organizer')
-- attandees
('Mulu', 'Teshome', 'mulu@example.com', 911234506, 'attendee'),
('Abebe', 'Kebede', 'abebe@example.com', 911234507, 'attendee'),
('Lily', 'Bekele', 'lily@example.com', 911234508, 'attendee'),
('Hanna', 'Tesfaye', 'hanna@example.com', 911234509, 'attendee'),
('Samuel', 'Yared', 'samuel@example.com', 911234510, 'attendee'),
('Almaz', 'Kidane', 'almaz@example.com', 911234511, 'attendee'),
('Biniam', 'Alemu', 'biniam@example.com', 911234512, 'attendee'),
('Tigist', 'Fikru', 'tigist@example.com', 911234513, 'attendee'),
('Yonas', 'Getachew', 'yonas@example.com', 911234514, 'attendee'),
('Helen', 'Tadesse', 'helen@example.com', 911234515, 'attendee');


-- events

INSERT INTO "events" ("title", "date", "starts_at", "ends_at", "venue_id", "organizer_id") VALUES
('Tech Conference 2025', '2025-10-15', '09:00', '17:00', 1, 1),
('Music Festival', '2025-10-20', '15:00', '23:00', 3, 2),
('Startup Pitch Night', '2025-10-18', '18:00', '21:00', 2, 3),
('Art Expo', '2025-11-01', '10:00', '20:00', 4, 4),
('Health Seminar', '2025-11-05', '09:00', '13:00', 5, 5),
('Coding Bootcamp', '2025-11-10', '08:00', '16:00', 6, 1),
('Book Fair', '2025-11-12', '09:00', '18:00', 7, 2),
('Charity Gala', '2025-11-15', '19:00', '23:00', 8, 3),
('Food Festival', '2025-11-18', '11:00', '22:00', 9, 4),
('Innovation Talk', '2025-11-20', '14:00', '18:00', 10, 5),
('Film Screening', '2025-11-22', '17:00', '20:00', 11, 1),
('Dance Competition', '2025-11-25', '15:00', '22:00', 12, 2),
('Startup Workshop', '2025-11-28', '09:00', '15:00', 13, 3),
('Photography Exhibit', '2025-12-01', '10:00', '19:00', 14, 4),
('Jazz Night', '2025-12-05', '20:00', '23:30', 15, 5);


-- registrations
INSERT INTO "registrations" ("user_id", "event_id") VALUES
(6, 1),  
(7, 1),  
(8, 2),  
(9, 2),  
(10, 3), 
(6, 3),  
(7, 4),  
(8, 5),  
(9, 6),  
(10, 7), 
(6, 8),  
(7, 9),  
(8, 10), 
(9, 11), 
(10, 12); 

-- payments
INSERT INTO "payments" ("registration_id", "amount", "status") VALUES
(1, 500, 'completed'),
(2, 500, 'completed'),
(3, 300, 'pending'),
(4, 300, 'completed'),
(5, 250, 'completed'),
(6, 500, 'completed'),
(7, 400, 'pending'),
(8, 200, 'completed'),
(9, 350, 'completed'),
(10, 150, 'completed'),
(11, 500, 'completed'),
(12, 300, 'completed'),
(13, 400, 'pending'),
(14, 250, 'completed'),
(15, 200, 'completed');




-- ******************************** QUERIES **************************

-- list all people with their role
SELECT "first_name", "last_name", "role" FROM people;

-- display all upcoming events
SELECT * FROM "upcoming_events";

-- all events and where they take place
SELECT e."title" AS event, v."name" as venue FROM events e
JOIN "venue" v ON v."id" = e."venue_id";

-- all registrations with users name and events title
SELECT p."first_name", p."last_name", e."title", p."role" FROM "people" p
JOIN "registrations" r ON r."user_id" = "p".id
JOIN "events" e ON e."id" = r."event_id"
ORDER BY p."first_name";

-- numer of registrations per event
SELECT e.title as event, COUNT(*) as reg_per_event FROM "registrations" r
JOIN "events" e ON e."id" = r."event_id"
GROUP BY e.id;

-- top 3 events with most income
SELECT "title", "income" FROM "event_payment_review" 
ORDER BY "income" DESC
LIMIT 3;


-- events with no registrations
SELECT e."title" FROM events e
LEFT JOIN "registrations" r ON r."event_id" = e."id"
WHERE r."id" IS NULL;


-- average price per event
SELECT e."title", AVG(p."amount") AS avg_ticket_price
FROM "events" e
JOIN registrations r ON r."event_id" = e."id"
JOIN payments p ON r."id" = p."registration_id"
GROUP BY e."id";
