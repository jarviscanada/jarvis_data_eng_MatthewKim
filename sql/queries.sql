-- PART 2: Data Modeling and DDL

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

CREATE TABLE cd.facilities(
	facid INTEGER PRIMARY KEY,
	name VARCHAR(100),
	membercost NUMERIC,
	guestcost NUMERIC,
	initialoutlay NUMERIC,
	monthlymaintenance NUMERIC
);

CREATE TABLE cd.bookings(
	bookid INTEGER PRIMARY KEY,
	facid INTEGER,
	memid INTEGER,
	starttime TIMESTAMP,
	slots INTEGER,
	FOREIGN KEY (facid) REFERENCES cd.facilities(facid),
	FOREIGN KEY (memid) REFERENCES cd.members(memid)
);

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
SELECT b.starttime
FROM cd.bookings b
INNER JOIN cd.members m
    ON b.memid = m.memid
WHERE m.firstname = 'David'
    AND m.surname = 'Farrell';

SELECT b.starttime as start, f.name
FROM cd.bookings b
INNER JOIN cd.facilities f
ON b.facid = f.facid
WHERE DATE(starttime) = DATE('2012-09-21') and (f.name LIKE 'Tennis%')
ORDER BY starttime;

SELECT m1.firstname as memfname, m1.surname as memsname, m2.firstname as recfname, m2.surname as recsname
FROM cd.members m1
LEFT JOIN cd.members m2
ON m2.memid = m1.recommendedby
ORDER BY m1.surname, m1.firstname;

SELECT DISTINCT m1.firstname, m1.surname
FROM cd.members m1
JOIN cd.members m2
ON m1.memid = m2.recommendedby
WHERE m2.recommendedby is not null
ORDER BY m1.surname, m1.firstname;

SELECT DISTINCT
	CONCAT(firstname,' ', surname) AS member,
	(SELECT CONCAT(firstname,' ', surname) FROM cd.members m2 WHERE m1.recommendedby = m2.memid) as recommender
FROM cd.members m1
ORDER BY member;

-- Aggregation

SELECT recommendedby, COUNT(*)
FROM cd.members
WHERE recommendedby is not null
GROUP BY recommendedby
ORDER BY recommendedby;

SELECT facid, sum(slots)
FROM cd.bookings
GROUP BY facid
ORDER BY facid;

SELECT facid, SUM(slots)
FROM cd.bookings
WHERE DATE(starttime) >= DATE('2012-09-01') AND DATE(starttime) <= DATE('2012-09-30')
GROUP BY facid
ORDER BY SUM(slots);

SELECT facid, EXTRACT(MONTH FROM starttime) as month, SUM(slots)
FROM cd.bookings
WHERE EXTRACT(YEAR FROM starttime) = '2012'
GROUP BY facid, EXTRACT(MONTH FROM starttime)
ORDER BY facid, month;

SELECT COUNT(DISTINCT(m.memid))
FROM cd.members m
INNER JOIN cd.bookings b
ON m.memid = b.memid;

SELECT surname, firstname, m.memid, MIN(starttime) AS starttime
FROM cd.members m
INNER JOIN cd.bookings b
    ON m.memid = b.memid
WHERE starttime >= '2012-09-01'
GROUP BY m.memid
ORDER BY m.memid;

SELECT(SELECT COUNT(*) FROM cd.members) as COUNT, firstname, surname
FROM cd.members;

SELECT ROW_NUMBER() over(ORDER BY joindate) as row_number, firstname, surname
FROM cd.members;

SELECT facid, total
FROM (
  	SELECT facid, SUM(slots) as total, rank() over(ORDER BY sum(slots) DESC) as rank
  	FROM cd.bookings
  	GROUP BY facid
  ) as ranked
WHERE rank = 1;

-- String

SELECT CONCAT(surname, ', ', firstname) as name
FROM cd.members;

SELECT memid, telephone
FROM cd.members
WHERE telephone ~ '[()]'
ORDER BY memid;

SELECT LEFT(surname, 1) as letter, count(*) as count
FROM cd.members
GROUP BY letter
HAVING count(*) > 0
ORDER BY letter;

