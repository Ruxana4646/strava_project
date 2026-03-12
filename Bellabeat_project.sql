create database bellabeat;
use bellabeat;

CREATE TABLE daily_activity_sleep (
    Id BIGINT,
    ActivityDate DATE,
    TotalSteps INT,
    TotalDistance FLOAT,
    TrackerDistance FLOAT,
    LoggedActivitiesDistance FLOAT,
    VeryActiveDistance FLOAT,
    ModeratelyActiveDistance FLOAT,
    LightActiveDistance FLOAT,
    SedentaryActiveDistance FLOAT,
    VeryActiveMinutes INT,
    FairlyActiveMinutes INT,
    LightlyActiveMinutes INT,
    SedentaryMinutes INT,
    Calories INT,
    ActivityLevel VARCHAR(20),
    Weekday VARCHAR(15),
    SleepDay DATE,
    TotalSleepRecords INT,
    TotalMinutesAsleep INT,
    TotalTimeInBed INT,
    SleepHours FLOAT,
    SleepEfficiency FLOAT
);

LOAD DATA LOCAL INFILE "C:/Users/hp/OneDrive/Desktop/New folder/bellabeat_final_data.csv"
INTO TABLE daily_activity_sleep
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS;

SELECT COUNT(*) FROM daily_activity_sleep

SELECT * FROM daily_activity_sleep limit 5;

SELECT * 
FROM daily_activity_sleep
WHERE SleepDay IS NULL
LIMIT 10;

-- Analysis of Merged Activity Data and Sleep day

-- Average Steps by Weekday
SELECT Weekday,
       AVG(TotalSteps) AS Avg_Steps
FROM daily_activity_sleep
GROUP BY Weekday
ORDER BY Avg_Steps DESC;

-- Activity Level vs Average Calories Burned
SELECT ActivityLevel,
       AVG(Calories) AS Avg_Calories
FROM daily_activity_sleep
GROUP BY ActivityLevel
ORDER BY Avg_Calories DESC;

-- Average Sleep Hours by Weekday
SELECT Weekday,
       AVG(SleepHours) AS Avg_Sleep_Hours
FROM daily_activity_sleep
WHERE SleepHours IS NOT NULL
GROUP BY Weekday
ORDER BY Avg_Sleep_Hours DESC;
-- Steps vs Sleep Efficiency
SELECT
    ROUND(AVG(TotalSteps)) AS Avg_Steps,
    ROUND(AVG(SleepEfficiency),2) AS Avg_Sleep_Efficiency
FROM daily_activity_sleep
WHERE SleepEfficiency IS NOT NULL;

-- Top 10 Most Active Days
SELECT Id,
       ActivityDate,
       TotalSteps,
       Calories
FROM daily_activity_sleep
ORDER BY TotalSteps DESC
LIMIT 10;

-- Sedentary Time vs Calories
SELECT
    AVG(SedentaryMinutes) AS Avg_Sedentary_Time,
    AVG(Calories) AS Avg_Calories
FROM daily_activity_sleep;

-- load Hourly step data
CREATE TABLE hourly_steps (
    Id BIGINT,
    ActivityHour DATETIME,
    StepTotal INT,
    Hour INT
);

LOAD DATA LOCAL INFILE "C:/Users/hp/OneDrive/Desktop/New folder/Hourly_step.csv"
INTO TABLE hourly_steps
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS;

ALTER TABLE hourly_steps
ADD ActivityDate DATE;
SET SQL_SAFE_UPDATES = 0;
UPDATE hourly_steps
SET ActivityDate = DATE(ActivityHour);

SELECT
    d.Id,
    d.ActivityDate,
    d.TotalSteps,
    h.Hour,
    h.StepTotal
FROM daily_activity_sleep d
JOIN hourly_steps h
ON d.Id = h.Id
AND d.ActivityDate = h.ActivityDate;

-- Most Active Hour of the Day
SELECT
    Hour,
    AVG(StepTotal) AS Avg_Steps
FROM hourly_steps
GROUP BY Hour
ORDER BY Hour;

-- Activity vs Sleep Relationship
SELECT
    d.SleepHours,
    AVG(h.StepTotal) AS Avg_Hourly_Steps
FROM daily_activity_sleep d
JOIN hourly_steps h
ON d.Id = h.Id
AND d.ActivityDate = h.ActivityDate
WHERE d.SleepHours IS NOT NULL
GROUP BY d.SleepHours
ORDER BY d.SleepHours;

-- Daily StepsSELECT
   SELECT
    d.ActivityDate,
    SUM(h.StepTotal) AS Hourly_Total,
    d.TotalSteps
FROM daily_activity_sleep d
JOIN hourly_steps h
ON d.Id = h.Id
AND d.ActivityDate = h.ActivityDate
GROUP BY d.ActivityDate, d.TotalSteps;

-- Loading Weight_log_data
CREATE TABLE weight_log (
    Id BIGINT,
    Date DATE,
    WeightKg FLOAT,
    WeightPounds FLOAT,
    Fat FLOAT,
    BMI FLOAT,
    IsManualReport BOOLEAN,
    LogId BIGINT
);

LOAD DATA LOCAL INFILE "C:/Users/hp/OneDrive/Desktop/weight_log_data.csv"
INTO TABLE weight_log
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS;

-- Join Query
SELECT
    d.Id,
    d.ActivityDate,
    d.TotalSteps,
    d.Calories,
    w.WeightKg,
    w.BMI
FROM daily_activity_sleep d
JOIN weight_log w
ON d.Id = w.Id
AND d.ActivityDate = w.Date;

-- Average Weight
SELECT
    ROUND(AVG(WeightKg),2) AS Avg_Weight
FROM weight_log;

-- Weight vs Calories Burned
SELECT
    w.WeightKg,
    AVG(d.Calories) AS Avg_Calories
FROM weight_log w
JOIN daily_activity_sleep d
ON w.Id = d.Id
AND w.Date = d.ActivityDate
GROUP BY w.WeightKg
ORDER BY w.WeightKg;

-- BMI Distribution
SELECT
    ROUND(AVG(BMI),2) AS Avg_BMI,
    MIN(BMI) AS Min_BMI,
    MAX(BMI) AS Max_BMI
FROM weight_log;

SELECT
    ROUND(AVG(d.TotalSteps)) AS Avg_Steps,
    ROUND(AVG(w.BMI),2) AS Avg_BMI
FROM daily_activity_sleep d
JOIN weight_log w
ON d.Id = w.Id
AND d.ActivityDate = w.Date;

-- Load Data Heart Rate
CREATE TABLE heart_rate (
    Id BIGINT,
    Time DATETIME,
    Value INT
);

LOAD DATA LOCAL INFILE "C:/Users/hp/OneDrive/Desktop/heart_rate_data.csv"
INTO TABLE heart_rate
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS;

SET SQL_SAFE_UPDATES = 0;
ALTER TABLE heart_rate
ADD ActivityDate DATE;
UPDATE heart_rate
SET ActivityDate = DATE(Time);

SELECT
    d.Id,
    d.ActivityDate,
    d.TotalSteps,
    d.Calories,
    AVG(h.Value) AS Avg_HeartRate
FROM daily_activity_sleep d
JOIN heart_rate h
ON d.Id = h.Id
AND d.ActivityDate = h.ActivityDate
GROUP BY d.Id, d.ActivityDate, d.TotalSteps, d.Calories;

SELECT
    ROUND(AVG(d.TotalSteps)) AS Avg_Steps,
    ROUND(AVG(h.Value),2) AS Avg_HeartRate
FROM daily_activity_sleep d
JOIN heart_rate h
ON d.Id = h.Id
AND d.ActivityDate = DATE(h.Time);

-- Creating views for Dashboard
CREATE VIEW user_activity_overview AS
SELECT
    d.Id,
    d.ActivityDate,
    d.Weekday,
    d.TotalSteps,
    d.Calories,
    d.VeryActiveMinutes,
    d.FairlyActiveMinutes,
    d.LightlyActiveMinutes,
    d.SedentaryMinutes,
    ROUND(AVG(h.Value),2) AS Avg_HeartRate
FROM daily_activity_sleep d
LEFT JOIN heart_rate h
ON d.Id = h.Id
AND d.ActivityDate = DATE(h.Time)
GROUP BY
    d.Id,
    d.ActivityDate,
    d.Weekday,
    d.TotalSteps,
    d.Calories,
    d.VeryActiveMinutes,
    d.FairlyActiveMinutes,
    d.LightlyActiveMinutes,
    d.SedentaryMinutes;
    
CREATE VIEW sleep_recovery_insights AS
SELECT
    Id,
    ActivityDate,
    Weekday,
    SleepHours,
    SleepEfficiency,
    TotalMinutesAsleep,
    TotalTimeInBed,
    CASE
        WHEN SleepHours >= 8 THEN 'Good Sleep'
        WHEN SleepHours BETWEEN 6 AND 8 THEN 'Moderate Sleep'
        ELSE 'Poor Sleep'
    END AS SleepCategory
FROM daily_activity_sleep
WHERE SleepHours IS NOT NULL;

CREATE VIEW engagement_trends AS
SELECT
    Id,
    Weekday,
    AVG(TotalSteps) AS AvgSteps,
    AVG(Calories) AS AvgCalories,
    AVG(VeryActiveMinutes) AS AvgVeryActiveMinutes,
    AVG(SedentaryMinutes) AS AvgSedentaryMinutes
FROM daily_activity_sleep
GROUP BY Id, Weekday;

CREATE VIEW hourly_activity_trend AS
SELECT
    Hour,
    AVG(StepTotal) AS AvgSteps
FROM hourly_steps
GROUP BY Hour
ORDER BY Hour;

SHOW FULL TABLES
WHERE TABLE_TYPE = 'VIEW';

CREATE OR REPLACE VIEW sleep_recovery_insights AS
SELECT
    Id,
    ActivityDate,
    Weekday,
    SleepHours,
    SleepEfficiency,
    TotalMinutesAsleep,
    TotalTimeInBed,
    CASE
        WHEN SleepHours >= 8 THEN 'Good Sleep'
        WHEN SleepHours BETWEEN 6 AND 8 THEN 'Moderate Sleep'
        ELSE 'Poor Sleep'
    END AS SleepCategory
FROM daily_activity_sleep
WHERE SleepHours > 0
AND TotalTimeInBed > 0;

CREATE OR REPLACE VIEW sleep_recovery_insights AS
SELECT
    Id,
    ActivityDate,
    Weekday,
    SleepHours,
    TotalMinutesAsleep,
    TotalTimeInBed,
    ROUND((TotalMinutesAsleep / TotalTimeInBed) * 100,2) AS SleepEfficiency,
    CASE
        WHEN SleepHours >= 8 THEN 'Good Sleep'
        WHEN SleepHours BETWEEN 6 AND 8 THEN 'Moderate Sleep'
        ELSE 'Poor Sleep'
    END AS SleepCategory
FROM daily_activity_sleep
WHERE SleepHours > 0
AND TotalTimeInBed > 0;

