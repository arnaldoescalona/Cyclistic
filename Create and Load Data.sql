CREATE TABLE IF NOT EXISTS yearly_bicycle_data (
    ride_id VARCHAR(50) PRIMARY KEY,
    rideable_type VARCHAR(50),
    started_at DATETIME,
    ended_at DATETIME,
    start_station_name VARCHAR(255),
    start_station_id VARCHAR(50),
    end_station_name VARCHAR(255),
    end_station_id VARCHAR(50),
    start_lat DECIMAL(10, 8),
    start_lng DECIMAL(11, 8),
    end_lat DECIMAL(10, 8),
    end_lng DECIMAL(11, 8),
    member_casual VARCHAR(50)
);

-- I did this process for every month starting from August until July 2025
LOAD DATA INFILE "C:/ProgramData/MySQL/MySQL Server 8.0/Uploadsyearly_bicycle_data/Bicycle/202408-divvy-tripdata.csv"
INTO TABLE `data_2024_08`
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 ROWS
(@ride_id, @rideable_type, @started_at, @ended_at, @start_station_name, @start_station_id, @end_station_name, @end_station_id, @start_lat, @start_lng, @end_lat, @end_lng, @member_casual)
SET
    ride_id = NULLIF(@ride_id, ''),
    rideable_type = NULLIF(@rideable_type, ''),
    started_at = NULLIF(@started_at, ''),
    ended_at = NULLIF(@ended_at, ''),
    start_station_name = NULLIF(@start_station_name, ''),
    start_station_id = NULLIF(@start_station_id, ''),
    end_station_name = NULLIF(@end_station_name, ''),
    end_station_id = NULLIF(@end_station_id, ''),
    start_lat = NULLIF(@start_lat, ''),
    start_lng = NULLIF(@start_lng, ''),
    end_lat = NULLIF(@end_lat, ''),
    end_lng = NULLIF(@end_lng, ''),
    member_casual = NULLIF(@member_casual, '');