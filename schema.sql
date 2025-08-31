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
    UNIQUE("user_id", "event_id") -- prevents person for registering again
);

-- Table for payments
CREATE TABLE payments (
    "id" INTEGER PRIMARY KEY AUTOINCREMENT,
    "registration_id" INTEGER,
    "amount" NUMERIC NOT NULL CHECK ("amount" != 0),
    "status" TEXT NOT NULL CHECK ("status" IN ('pending', 'completed', 'refunded')),
    FOREIGN KEY ("registration_id") REFERENCES registrations("id") ON DELETE CASCADE
);