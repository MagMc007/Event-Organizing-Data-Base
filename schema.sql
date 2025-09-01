-- ************************** TABLES *****************************

-- Table for users 
CREATE TABLE people (
    "id" INTEGER PRIMARY KEY AUTOINCREMENT,
    "first_name" TEXT NOT NULL,
    "last_name" TEXT,
    "email" TEXT UNIQUE,
    "phone" NUMERIC NOT NULL UNIQUE,
    "role" TEXT NOT NULL CHECK ("role" IN ('attendee', 'organizer'))
);

-- Table for venue
CREATE TABLE venue (
    "id" INTEGER PRIMARY KEY AUTOINCREMENT,
    "name" TEXT NOT NULL UNIQUE, 
    "capacity" INTEGER NOT NULL,
    "location" TEXT NOT NULL
);

-- Table for events 
CREATE TABLE events (
    "id" INTEGER PRIMARY KEY AUTOINCREMENT,
    "title" TEXT NOT NULL,
    "date" NUMERIC NOT NULL,
    "starts_at" NUMERIC NOT NULL,
    "ends_at" NUMERIC NOT NULL,
    "venue_id" INTEGER, 
    "organizer_id" INTEGER, 
    FOREIGN KEY ("venue_id") REFERENCES venue("id") ON DELETE CASCADE,
    FOREIGN KEY ("organizer_id") REFERENCES people("id") ON DELETE CASCADE,
    CHECK (ends_at > starts_at)
);

-- Table for registrations
CREATE TABLE registrations (
    "id" INTEGER PRIMARY KEY AUTOINCREMENT,
    "registered_at" NUMERIC NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "user_id" INTEGER,
    "event_id" INTEGER,
    FOREIGN KEY ("user_id") REFERENCES people("id") ON DELETE CASCADE,
    FOREIGN KEY ("event_id") REFERENCES events("id") ON DELETE CASCADE, 
    UNIQUE("user_id", "event_id") -- prevent a person for registering again
);

-- Table for payments
CREATE TABLE payments (
    "id" INTEGER PRIMARY KEY AUTOINCREMENT,
    "registration_id" INTEGER,
    "amount" NUMERIC NOT NULL CHECK ("amount" != 0),
    "status" TEXT NOT NULL CHECK ("status" IN ('pending', 'completed', 'refunded')),
    FOREIGN KEY ("registration_id") REFERENCES registrations("id") ON DELETE CASCADE
);

-- Table for cancelled seats from events
CREATE TABLE cancelled_registration (
    "id" INTEGER PRIMARY KEY AUTOINCREMENT,
    "payment_id" INTEGER,
    "user_id" INTEGER,
    "event_id" INTEGER,
    "cancelled_at" DATETIME DEFAULT CURRENT_TIMESTAMP
);

-- *******************  INDEXES  *************************

-- People table

CREATE INDEX "idx_people_name" ON "people" ("first_name", "last_name"); 
-- Helps search by first_name or full_name

-- Events table

CREATE INDEX "idx_events_venue_organizer" ON "events" ("venue_id", "organizer_id"); 
-- Speeds up queries filtering by both venue and organizer
CREATE INDEX "idx_events_organizer" ON "events" ("organizer_id"); 
-- Speeds up queries filtering by a single organizer
CREATE INDEX "idx_events_venue" ON "events" ("venue_id"); 
-- Speeds up queries filtering by a single venue


-- Registrations table

CREATE INDEX "idx_registrations_user_event" ON "registrations" ("user_id", "event_id"); 
-- Speeds up queries of events a user is registered for
CREATE INDEX "idx_registrations_event" ON "registrations" ("event_id"); 
-- Speeds up queries of users registered for a specific event

-- Payments table

CREATE INDEX "idx_payments_registration_status" ON "payments" ("registration_id", "status"); 
-- Speeds up queries for a registration with specific payment status
CREATE INDEX "idx_payments_status" ON "payments" ("status"); 
-- Speeds up queries filtering payments by status alone
CREATE INDEX "idx_payments_amount" ON "payments" ("amount"); 
-- Speeds up queries filtering payments by amount


-- ************************ VIEWS *****************************

-- view for all people registered for an event ordered by event and the peoples name
CREATE VIEW "view_people_in_event" AS
SELECT "first_name","last_name", "phone", "events"."title" FROM "people" 
JOIN "registrations" ON "user_id" = "people"."id"
JOIN "events" ON "event_id" = "events"."id"
ORDER BY "events"."title", "first_name";

-- view for all the payment status of people
CREATE VIEW "people_payment_status" AS
SELECT "first_name", "last_name", "phone", "payments"."status" FROM "people"
JOIN "registrations" ON "people"."id" = "registrations"."user_id"
JOIN "payments" ON "registrations"."id" = "payments"."registration_id"
ORDER BY "first_name";

-- view for payment summary per event
CREATE VIEW "event_payment_review" AS
SELECT "events"."title", "venue"."location", SUM("payments"."amount") as income FROM "events"
JOIN "registrations" ON "registrations"."event_id" = "events"."id"
JOIN "venue" ON "venue"."id" = "events"."venue_id"
JOIN "payments" ON "registrations"."id" = "payments"."registration_id"
WHERE "payments"."status" = 'completed'
GROUP BY "events"."id"
ORDER BY "events"."title";


-- view for upcoming events
CREATE VIEW "upcoming_events" AS
SELECT * FROM "events" 
WHERE starts_at >= CURRENT_TIMESTAMP;


-- ************************ TRIGGERS ***************************

-- to make sure capacity of venue is not exceeded

CREATE TRIGGER "limit_capacity"
BEFORE INSERT ON "payments"
BEGIN
    SELECT
        CASE
            WHEN (SELECT COUNT(*) 
                  FROM "payments" AS p
                  JOIN "registrations" AS r ON p."registration_id" = r."id"
                  JOIN "events" AS e ON r."event_id" = e."id"
                  JOIN "venue" AS v ON e."venue_id" = v."id"
                  WHERE e."id" = (
                    SELECT r2."event_id" 
                    FROM "registrations" AS r2 
                    WHERE r2."id" = NEW."registration_id")
                 )
                  >= 
                 (
                  SELECT v."capacity"
                  FROM "events" AS e
                  JOIN "venue" AS v ON e."venue_id" = v."id"
                  WHERE e."id" = (SELECT r2."event_id" 
                                 FROM "registrations" AS r2 
                                 WHERE r2."id" = NEW."registration_id")
                 )
            THEN RAISE(ABORT, 'Venue capacity exceeded')
        END;
END;


-- to do cancellations for refunds
CREATE TRIGGER "cancelled_logs" 
AFTER DELETE ON "payments"
BEGIN
    INSERT INTO cancelled_registration ("payment_id", "user_id", "event_id")
    SELECT OLD."id", r."user_id", r."event_id"
    FROM registrations r
    WHERE r."id" = OLD."registration_id";
END;

 
-- prevent event overlap at the same venue and time

CREATE TRIGGER "check_overlap"
BEFORE INSERT ON "events"
BEGIN
    SELECT 
        CASE
            WHEN (
                SELECT 1 FROM "events" e
                WHERE e."venue_id" = NEW."venue_id" AND 
                (
                    (NEW."starts_at" BETWEEN e."starts_at" AND e."ends_at") OR
                    (NEW."ends_at" BETWEEN e."starts_at" AND e."ends_at") OR 
                    (e."starts_at" BETWEEN NEW."starts_at" AND NEW."ends_at") OR
                    (e."ends_at" BETWEEN NEW."starts_at" AND NEW."ends_at")
                )
            )
            THEN RAISE(ABORT, 'Venue Occupied: EVENT TIME CONFLICT')
        END;
END;