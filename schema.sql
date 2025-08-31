-- Table for users 
CREATE TABLE users (
    "id" INTEGER PRIMARY KEY AUTOINCREMENT,
    "first_name" TEXT NOT NULL,
    "last_name" TEXT,
    "email" TEXT UNIQUE,
    "phone" TEXT NOT NULL UNIQUE,
    "role" TEXT NOT NULL CHECK ("role" IN ("attendee", "organizer"))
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
    "date" TEXT NOT NULL,
    "starts_at" TEXT NOT NULL,
    "ends_at" TEXT NOT NULL,
    "venue_id" INTEGER, 
    "organizer_id" INTEGER, 
    FOREIGN KEY ("venue_id") REFERENCES venue("id") ON DELETE CASCADE,
    FOREIGN KEY ("organizer_id") REFERENCES users("id") ON DELETE CASCADE
);

-- Table for registrations
CREATE TABLE registrations (
    "id" INTEGER PRIMARY KEY AUTOINCREMENT,
    "registered_at" TEXT NOT NULL,
    "user_id" INTEGER,
    "event_id" INTEGER,
    FOREIGN KEY ("user_id") REFERENCES users("id") ON DELETE CASCADE,
    FOREIGN KEY ("event_id") REFERENCES events("id") ON DELETE CASCADE
);

-- Table for payments
CREATE TABLE payments (
    "id" INTEGER PRIMARY KEY AUTOINCREMENT,
    "registration_id" INTEGER,
    "amount" REAL NOT NULL,
    "status" TEXT NOT NULL CHECK ("status" IN ("pending", "completed")),
    FOREIGN KEY ("registration_id") REFERENCES registrations("id") ON DELETE CASCADE
);