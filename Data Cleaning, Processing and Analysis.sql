-- 1, Data Verification

SELECT *
FROM yearly_bicycle_data;

SELECT COUNT(ride_id), COUNT(DISTINCT ride_id) 
FROM bicycle.yearly_bicycle_data;

SELECT DISTINCT rideable_type
FROM yearly_bicycle_data;

SELECT DISTINCT started_at
FROM yearly_bicycle_data;

SELECT DISTINCT ended_at
FROM yearly_bicycle_data;

SELECT DISTINCT member_casual
FROM yearly_bicycle_data;

-- I verified that the data was copied correctly, with no missing nor duplicate values.  
-- I compared the number of rows on each table to the number of rows with the date of that month in the new table
SELECT MONTH(started_at), COUNT(*) AS month
FROM bicycle.yearly_bicycle_data
GROUP BY MONTH(started_at);

-- 2. Process

ALTER TABLE yearly_bicycle_data
RENAME COLUMN member_casual TO rider_type;

-- I created 2 more columns called ride_length and day_of_trip.
ALTER TABLE yearly_bicycle_data
ADD COLUMN ride_length FLOAT,
ADD COLUMN day_of_trip TINYINT;

UPDATE  yearly_bicycle_data
SET ride_length = TIMESTAMPDIFF(SECOND, started_at, ended_at)/60.0,
	day_of_trip = DAYOFWEEK(started_at);
    
SELECT COUNT(*)
FROM bicycle.yearly_bicycle_data
WHERE ride_length <= 0;

-- I decided to delete these rows, because they were wrong data
DELETE FROM yearly_bicycle_data
WHERE duration_in_secs <= 0;

-- 3. Analyze

SELECT rider_type, 
	AVG(ride_length) AS avg_length,	
	COUNT(ride_length) AS total_trips
FROM yearly_bicycle_data
GROUP BY rider_type;

-- See the avg length and total trips for each day of the week for each rider type
SELECT rider_type, 
	day_of_trip,
	AVG(ride_length) AS avg_length,	
	COUNT(ride_length) AS total_trips
FROM yearly_bicycle_data
GROUP BY rider_type, day_of_trip
ORDER BY rider_type, day_of_trip;

-- I then proceed to look for the percentage of rides done on each day of the week, from the total of rides, by each rider type.
WITH day_tally AS(
	SELECT
		rider_type,
        day_of_trip,
		AVG(ride_length) AS avg_length,	
		COUNT(ride_length) AS total_trips
	FROM yearly_bicycle_data
	GROUP BY rider_type, day_of_trip
), total_rides AS(
	SELECT rider_type, SUM(total_trips) AS total
    FROM day_tally
	GROUP BY rider_type
)
SELECT d.rider_type, d.day_of_trip, d.total_trips, d.total_trips/t.total AS percentage 
FROM day_tally AS d
JOIN total_rides AS t
ON d.rider_type = t.rider_type
ORDER BY d.rider_type, d.day_of_trip;

-- I proceeded to divide the data by months, to see if there's any trends that I can see.
SELECT rider_type, 
	MONTH(started_at) as `month`, 
	AVG(ride_length) AS avg_duration,
	COUNT(ride_length) AS total_trips
FROM yearly_bicycle_data
GROUP BY rider_type, `month`
ORDER BY rider_type, `month`;

-- Also decided to check which days were more common for each month:
WITH day_tally_per_month AS (
	SELECT rider_type, 
		day_of_trip, 
		MONTH(started_at) AS `month`, 
		COUNT(ride_length) AS tally
    FROM yearly_bicycle_data
    GROUP BY rider_type, day_of_trip, `month`
), max_tally_per_month AS(
	SELECT rider_type, 
		`month`,
        MAX(tally) AS max_tally
	FROM day_tally_per_month
	GROUP BY rider_type, `month`
)
SELECT d.rider_type, d.`month`, d.day_of_trip, d.tally
FROM day_tally_per_month AS d
INNER JOIN max_tally_per_month AS m
ON d.tally = m.max_tally
ORDER BY rider_type, `month`;

-- I then decided to see during which hours of the day, the riders were more likely to use the service
SELECT rider_type, HOUR(started_at) AS time_of_day, COUNT(ride_id)
FROM yearly_bicycle_data
GROUP BY rider_type, time_of_day
ORDER BY rider_type, time_of_day;

-- And by percentage
WITH hour_tally AS(
	SELECT rider_type, HOUR(started_at) AS time_of_day, COUNT(ride_id) AS tally
	FROM yearly_bicycle_data
	GROUP BY rider_type, time_of_day
	ORDER BY rider_type, time_of_day
), total_rides AS(
	SELECT rider_type, 
	SUM(tally) AS total_trips
	FROM hour_tally
	GROUP BY rider_type
)
SELECT h.rider_type, h.time_of_day, h.tally, h.tally/t.total_trips AS percentage_per_hour
FROM hour_tally AS h
INNER JOIN total_rides AS t
ON h.rider_type = t.rider_type
ORDER BY h.rider_type, h.time_of_day;

-- Also decided to check the latitudes and longitudes they used (after checking none are NULL)
SELECT rider_type, start_lat, start_lng, COUNT(*) AS start_location_count
FROM yearly_bicycle_data
GROUP BY rider_type, start_lat, start_lng
ORDER BY start_location_count DESC;

SELECT rider_type, end_lat, end_lng, COUNT(*) AS end_location_count
FROM yearly_bicycle_data
GROUP BY rider_type, end_lat, end_lng
ORDER BY end_location_count DESC;
