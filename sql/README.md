# Introduction

# SQL Queries

###### Table Setup (DDL)

```sql
CREATE SCHEMA IF NOT EXISTS cd;

CREATE TABLE cd.members (
    memid INTEGER PRIMARY KEY,
    surname VARCHAR(200),
    firstname VARCHAR(200),
    address VARCHAR(300),
    zipcode INTEGER,
    telephone VARCHAR(20),
    recommendedby INTEGER,
    joindate TIMESTAMP,
    FOREIGN KEY (recommendedby) REFERENCES cd.members(memid)
);

CREATE TABLE cd.facilities (
    facid INTEGER PRIMARY KEY,
    name VARCHAR(100),
    membercost NUMERIC,
    guestcost NUMERIC,
    initialoutlay NUMERIC,
    monthlymaintenance NUMERIC
);

CREATE TABLE cd.bookings (
    bookid INTEGER PRIMARY KEY,
    facid INTEGER,
    memid INTEGER,
    starttime TIMESTAMP,
    slots INTEGER,
    FOREIGN KEY (facid) REFERENCES cd.facilities(facid),
    FOREIGN KEY (memid) REFERENCES cd.members(memid)
);
```

###### Question 1: Show all members

```sql
SELECT *
FROM cd.members;
```

-- PART 3: Practice SQL Queries

-- Modifying Data

INSERT INTO cd.facilities (facid, name, membercost, guestcost, initialoutlay, monthlymaintenance)
VALUES (9, 'Spa', 20, 30, 100000, 800);

INSERT INTO cd.facilities (facid, name, membercost, guestcost, initialoutlay, monthlymaintenance)
VALUES ((select max(facid)+1 from cd.facilities), 'Spa', 20, 30, 100000, 800);

UPDATE cd.facilities
SET initialoutlay = 10000
WHERE facid=1;

UPDATE cd.facilities
SET
	membercost = 1.1*(SELECT membercost FROM cd.facilities WHERE facid=0),
	guestcost = 1.1*(SELECT guestcost FROM cd.facilities WHERE facid=0)
WHERE facid = 1;

DELETE FROM cd.bookings;

DELETE FROM cd.members
WHERE memid = 37;

-- Basics
SELECT facid, name, membercost, monthlymaintenance
FROM cd.facilities
WHERE membercost < (monthlymaintenance)/50
and membercost != 0;

SELECT facid, name, membercost, guestcost, initialoutlay, monthlymaintenance
FROM cd.facilities
WHERE name like '%Tennis%';

SELECT facid, name, membercost, guestcost, initialoutlay, monthlymaintenance
FROM cd.facilities
WHERE facid in (1,5);

SELECT memid, surname, firstname, joindate
FROM cd.members
WHERE date(joindate) >= date('2012-09-01');

SELECT surname
FROM cd.members
UNION
SELECT name
FROM cd.facilities;

-- Join
