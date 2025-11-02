-- OTT_Analytics_Project.sql
-- Complete SQL file: Questions 1 - 40
-- Tables: users, subscriptions, content, watch_history, feedback

-- 1️⃣ USERS TABLE
CREATE TABLE users (
    user_id INT PRIMARY KEY,
    signup_date DATE,
    region VARCHAR(50)
);

-- 2️⃣ SUBSCRIPTIONS TABLE
CREATE TABLE subscriptions (
    user_id INT,
    plan_name VARCHAR(50),
    monthly_price DECIMAL(10,2),
    start_date DATE,
    end_date DATE,
    FOREIGN KEY (user_id) REFERENCES users(user_id)
);

-- 3️⃣ CONTENT TABLE
CREATE TABLE content (
    content_id INT PRIMARY KEY,
    title VARCHAR(100),
    genre VARCHAR(50),
    release_year INT,
    rating DECIMAL(3,1)
);

-- 4️⃣ WATCH_HISTORY TABLE
CREATE TABLE watch_history (
    user_id INT,
    content_id INT,
    watch_date DATE,
    watch_duration INT,  -- in minutes
    FOREIGN KEY (user_id) REFERENCES users(user_id),
    FOREIGN KEY (content_id) REFERENCES content(content_id)
);

-- 5️⃣ FEEDBACK TABLE
CREATE TABLE feedback (
    user_id INT,
    content_id INT,
    rating INT,
    feedback_date DATE,
    FOREIGN KEY (user_id) REFERENCES users(user_id),
    FOREIGN KEY (content_id) REFERENCES content(content_id)
);

-- ---------------------------
-- Sample INSERTS (example data)
-- ---------------------------

INSERT INTO users VALUES
(1, '2024-01-01', 'India'),
(2, '2024-01-10', 'USA'),
(3, '2024-02-05', 'India'),
(4, '2024-03-01', 'UK');

INSERT INTO subscriptions VALUES
(1, 'Premium', 499.00, '2024-01-01', NULL),
(2, 'Basic', 199.00, '2024-01-10', '2024-04-10'),
(3, 'Standard', 299.00, '2024-02-05', NULL),
(4, 'Basic', 199.00, '2024-03-01', NULL);

INSERT INTO content VALUES
(101, 'Mirzapur', 'Action', 2020, 4.5),
(102, 'Panchayat', 'Comedy', 2022, 4.8),
(103, 'Sacred Games', 'Thriller', 2018, 4.2),
(104, 'The Family Man', 'Action', 2021, 4.7),
(105, 'Made in Heaven', 'Drama', 2023, 4.1);

INSERT INTO watch_history VALUES
(1, 101, '2024-03-10', 120),
(1, 102, '2024-03-11', 90),
(1, 104, '2024-04-01', 100),
(2, 101, '2024-03-05', 40),
(2, 103, '2024-03-20', 60),
(3, 102, '2024-03-12', 180),
(3, 105, '2024-04-10', 150),
(4, 105, '2024-04-05', 200);

INSERT INTO feedback VALUES
(1, 101, 5, '2024-03-11'),
(1, 102, 4, '2024-03-12'),
(2, 101, 3, '2024-03-06'),
(3, 105, 5, '2024-04-12'),
(4, 105, 4, '2024-04-06');

ALTER TABLE content
ADD COLUMN content_length INT;

UPDATE content
SET content_length = CASE 
    WHEN genre = 'Action' THEN 130
    WHEN genre = 'Drama' THEN 100
    WHEN genre = 'Comedy' THEN 90
    WHEN genre = 'Adventure' THEN 120
    ELSE 110
END;

-- ----------------------------------------------------------------------------
-- Question 1️⃣ — Find total active users
-- 🧠 Task: Count how many users currently have an active subscription (no end date).
-- 🗂 Tables Involved: subscriptions(user_id, start_date, end_date, monthly_price)
SELECT
    COUNT(*) AS total_active_users
FROM subscriptions
WHERE end_date IS NULL;

-- ----------------------------------------------------------------------------
-- Question 2️⃣ — Monthly revenue trend
-- 🧠 Task: Calculate total revenue generated per month.
-- 🗂 Tables Involved: subscriptions(start_date, monthly_price)
SELECT
    TO_CHAR(start_date, 'YYYY-MM') AS month,
    SUM(monthly_price) AS total_revenue
FROM subscriptions
GROUP BY TO_CHAR(start_date, 'YYYY-MM')
ORDER BY month;

-- ----------------------------------------------------------------------------
-- Question 3️⃣ — Top 5 most watched movies
-- 🧠 Task: Find top 5 movies based on total watch time.
-- 🗂 Tables Involved: watch_history(content_id, watch_duration)
SELECT
    content_id AS movie_id,
    SUM(watch_duration) AS total_watch_time
FROM watch_history
GROUP BY content_id
ORDER BY total_watch_time DESC
LIMIT 5;

-- ----------------------------------------------------------------------------
-- Question 4️⃣ — Average watch time per user
-- 🧠 Task: Find each user’s average daily watch duration.
-- 🗂 Tables Involved: watch_history(user_id, watch_duration)
SELECT
    user_id,
    ROUND(AVG(watch_duration), 2) AS avg_watch_time
FROM watch_history
GROUP BY user_id
ORDER BY user_id;

-- ----------------------------------------------------------------------------
-- Question 5️⃣ — Total watch time by genre
-- 🧠 Task: Which genres are most watched?
-- 🗂 Tables Involved: content(content_id, genre), watch_history(content_id, watch_duration)
SELECT
    c.genre,
    SUM(w.watch_duration) AS total_watch_time
FROM content c
JOIN watch_history w
    ON c.content_id = w.content_id
GROUP BY c.genre
ORDER BY total_watch_time DESC;

-- ----------------------------------------------------------------------------
-- Question 6️⃣ — New subscribers by month
-- 🧠 Task: Count how many users subscribed for the first time in each month.
-- 🗂 Tables Involved: subscriptions(user_id, start_date)
SELECT
    month,
    COUNT(*) AS new_subscribers
FROM (
    SELECT
        user_id,
        TO_CHAR(MIN(start_date), 'YYYY-MM') AS month
    FROM subscriptions
    GROUP BY user_id
) AS first_sub
GROUP BY month
ORDER BY month;

-- ----------------------------------------------------------------------------
-- Question 7️⃣ — Heavy content consumers
-- 🧠 Task: Find users who watched 3 or more distinct contents in a single day.
-- 🗂 Tables Involved: watch_history(user_id, watch_date, content_id)
SELECT
    user_id,
    watch_date,
    COUNT(DISTINCT content_id) AS total_contents_watched
FROM watch_history
GROUP BY user_id, watch_date
HAVING COUNT(DISTINCT content_id) >= 3;

-- ----------------------------------------------------------------------------
-- Question 8️⃣ — Most watched content per genre
-- 🧠 Task: Find top content (movie/show) in each genre by total watch time.
-- 🗂 Tables Involved: content(content_id, title, genre), watch_history(content_id, watch_duration)
WITH genre_watch AS (
    SELECT
        c.genre,
        c.content_id,
        c.title,
        SUM(w.watch_duration) AS total_watch_time,
        RANK() OVER (PARTITION BY c.genre ORDER BY SUM(w.watch_duration) DESC) AS rnk
    FROM content c
    JOIN watch_history w
        ON c.content_id = w.content_id
    GROUP BY c.genre, c.content_id, c.title
)
SELECT
    genre,
    content_id,
    title,
    total_watch_time
FROM genre_watch
WHERE rnk = 1
ORDER BY genre;

-- ----------------------------------------------------------------------------
-- Question 9️⃣ — Favorite genre per user
-- 🧠 Task: Find each user’s most-watched genre based on total watch duration.
-- 🗂 Tables Involved: content(content_id, genre), watch_history(user_id, content_id, watch_duration)
WITH genre_data AS (
    SELECT
        w.user_id,
        c.genre AS favourite_genre,
        SUM(w.watch_duration) AS total_watch_time,
        RANK() OVER (PARTITION BY w.user_id ORDER BY SUM(w.watch_duration) DESC) AS rnk
    FROM content c
    JOIN watch_history w
        ON c.content_id = w.content_id
    GROUP BY w.user_id, c.genre
)
SELECT
    user_id,
    favourite_genre,
    total_watch_time
FROM genre_data
WHERE rnk = 1;

-- ----------------------------------------------------------------------------
-- Question 🔟 — Binge watchers (watched >300 mins in one day)
-- 🧠 Task: Find all users who watched more than 300 minutes in a day.
-- 🗂 Tables Involved: watch_history(user_id, watch_date, watch_duration)
SELECT
    user_id,
    watch_date,
    SUM(watch_duration) AS total_watch_time
FROM watch_history
GROUP BY user_id, watch_date
HAVING SUM(watch_duration) > 300;

-- ----------------------------------------------------------------------------
-- Question 10 — Calculate User Retention After Subscription
-- 🎯 Task:
-- Find how many users continued watching content within 7 days after their subscription start date.
-- 🗂 Tables Involved: subscriptions(user_id, start_date), watch_history(user_id, watch_date)
SELECT
    s.user_id,
    s.start_date,
    CASE
        WHEN COUNT(w.content_id) > 0 THEN 'Active'
        ELSE 'Inactive'
    END AS first_week_activity
FROM subscriptions s
LEFT JOIN watch_history w
    ON s.user_id = w.user_id
    AND w.watch_date BETWEEN s.start_date AND s.start_date + INTERVAL '7 days'
GROUP BY s.user_id, s.start_date
ORDER BY s.user_id;

-- ----------------------------------------------------------------------------
-- Monthly active users (unique users per month)
-- 🗂 Tables Involved: watch_history(user_id, watch_date)
SELECT
    TO_CHAR(watch_date, 'YYYY-MM') AS month,
    COUNT(DISTINCT user_id) AS active_users
FROM watch_history
GROUP BY TO_CHAR(watch_date, 'YYYY-MM')
ORDER BY month;

-- ----------------------------------------------------------------------------
-- Question 12 — Monthly Revenue Growth Percentage
-- 🎯 Task:
-- Find month-over-month growth percentage in total subscription revenue.
-- 🗂 Tables Involved: subscriptions(start_date, monthly_price)
WITH month_stats AS (
    SELECT
        TO_CHAR(start_date, 'YYYY-MM') AS month,
        SUM(monthly_price) AS total_revenue
    FROM subscriptions
    GROUP BY TO_CHAR(start_date, 'YYYY-MM')
)
SELECT
    month,
    total_revenue,
    ROUND(((total_revenue - LAG(total_revenue) OVER (ORDER BY month)) /
           NULLIF(LAG(total_revenue) OVER (ORDER BY month), 0)) * 100, 2) AS growth_percentage
FROM month_stats
ORDER BY month;

-- ----------------------------------------------------------------------------
-- Question 13 — Average Revenue Per User (ARPU) by Month
-- 🎯 Task:
-- Find ARPU for each month (based on subscription start_date).
-- 🗂 Tables Involved: subscriptions(user_id, start_date, monthly_price)
SELECT
    TO_CHAR(start_date, 'YYYY-MM') AS month,
    SUM(monthly_price) AS total_revenue,
    COUNT(DISTINCT user_id) AS active_users,
    ROUND(SUM(monthly_price) / NULLIF(COUNT(DISTINCT user_id), 0), 2) AS arpu
FROM subscriptions
GROUP BY TO_CHAR(start_date, 'YYYY-MM')
ORDER BY month;

-- ----------------------------------------------------------------------------
-- Question 14 — Find the Longest Watch Streak for Each User
-- 🎯 Task:
-- Determine the maximum number of consecutive days each user has watched something.
-- 🗂 Tables Involved: watch_history(user_id, watch_date)
WITH grp_stats AS (
    SELECT
        user_id,
        watch_date,
        watch_date - (ROW_NUMBER() OVER (PARTITION BY user_id ORDER BY watch_date) * INTERVAL '1 day') AS grp
    FROM watch_history
    GROUP BY user_id, watch_date
),
streak_stats AS (
    SELECT
        user_id,
        COUNT(*) AS streak_length
    FROM grp_stats
    GROUP BY user_id, grp
)
SELECT
    user_id,
    MAX(streak_length) AS longest_streak
FROM streak_stats
GROUP BY user_id
ORDER BY longest_streak DESC
LIMIT 1;

-- ----------------------------------------------------------------------------
-- Question 15 — Find Churned Users
-- 🎯 Task:
-- Find users who have cancelled their subscription (end_date IS NOT NULL) and have not watched any content after that end_date.
-- 🗂 Tables Involved: subscriptions(user_id, end_date), watch_history(user_id, watch_date)
SELECT
    s.user_id,
    s.end_date,
    CASE
        WHEN COUNT(w.watch_date) > 0 THEN 'Active after cancellation'
        ELSE 'Churned'
    END AS churn_status
FROM subscriptions s
LEFT JOIN watch_history w
    ON s.user_id = w.user_id
    AND w.watch_date > s.end_date
WHERE s.end_date IS NOT NULL
GROUP BY s.user_id, s.end_date
ORDER BY s.end_date;

-- ----------------------------------------------------------------------------
-- Question 16 — Top 3 content categories by total watch time
-- 🎯 Task:
-- Find the top 3 genres with the highest total watch time.
-- 🗂 Tables Involved: content(content_id, genre), watch_history(content_id, watch_duration)
SELECT
    c.genre,
    SUM(w.watch_duration) AS total_watch_time
FROM content c
JOIN watch_history w
    ON c.content_id = w.content_id
GROUP BY c.genre
ORDER BY total_watch_time DESC
LIMIT 3;

-- ----------------------------------------------------------------------------
-- Question 17 — Top 5 users by total watch time
-- 🎯 Task:
-- Find top 5 users who spent most total time watching content.
-- 🗂 Tables Involved: watch_history(user_id, watch_duration)
SELECT
    user_id,
    SUM(watch_duration) AS total_watch_time
FROM watch_history
GROUP BY user_id
ORDER BY total_watch_time DESC
LIMIT 5;

-- ----------------------------------------------------------------------------
-- Question 18 — Total watch time by release year
-- 🎯 Task:
-- Find total watch time grouped by content release year.
-- 🗂 Tables Involved: content(release_year), watch_history(content_id, watch_duration)
SELECT
    c.release_year,
    SUM(w.watch_duration) AS total_watch_time
FROM content c
JOIN watch_history w
    ON c.content_id = w.content_id
GROUP BY c.release_year
ORDER BY total_watch_time DESC;

-- ----------------------------------------------------------------------------
-- Question 19 — Avg rating and total watch time per genre
-- 🎯 Task:
-- For each genre find average content rating and total watch time.
-- 🗂 Tables Involved: content(genre, rating), watch_history(content_id, watch_duration)
SELECT
    c.genre,
    ROUND(AVG(c.rating), 2) AS avg_rating,
    SUM(w.watch_duration) AS total_watch_time
FROM content c
JOIN watch_history w
    ON c.content_id = w.content_id
GROUP BY c.genre
ORDER BY total_watch_time DESC;

-- ----------------------------------------------------------------------------
-- Question 20 — Identify Underperforming Content
-- 🎯 Task:
-- Find content whose average watch duration is < 50% of content_length.
-- 🗂 Tables Involved: content(content_id, title, content_length), watch_history(content_id, watch_duration)
SELECT
    c.content_id,
    c.title,
    c.genre,
    ROUND(AVG(w.watch_duration), 2) AS avg_watch_duration,
    c.content_length,
    CASE
        WHEN AVG(w.watch_duration) < 0.5 * c.content_length THEN 'Underperforming'
        ELSE 'Performing well'
    END AS performance_status
FROM content c
JOIN watch_history w
    ON c.content_id = w.content_id
GROUP BY c.content_id, c.title, c.genre, c.content_length
ORDER BY avg_watch_duration ASC;

-- ----------------------------------------------------------------------------
-- Question 21 — Genre-wise Engagement Level Analysis
-- 🎯 Task:
-- For each genre calculate average engagement percentage = AVG(w.watch_duration) / AVG(c.content_length) * 100
-- 🗂 Tables Involved: content(content_id, genre, content_length), watch_history(content_id, watch_duration)
SELECT
    c.genre,
    ROUND(AVG(w.watch_duration) / NULLIF(AVG(c.content_length), 0) * 100, 2) AS avg_engagement_percentage
FROM content c
JOIN watch_history w
    ON c.content_id = w.content_id
GROUP BY c.genre
ORDER BY avg_engagement_percentage;

-- ----------------------------------------------------------------------------
-- Question 22 — Genre-wise User Retention Rate
-- 🎯 Task:
-- For each genre, how many users who watched it in a month also watched it next month?
-- 🗂 Tables Involved: content(content_id, genre), watch_history(user_id, watch_date, content_id)
WITH stats AS (
    SELECT
        w.user_id,
        c.genre,
        TO_CHAR(w.watch_date, 'YYYY-MM') AS month
    FROM content c
    JOIN watch_history w
        ON c.content_id = w.content_id
    GROUP BY w.user_id, c.genre, TO_CHAR(w.watch_date, 'YYYY-MM')
),
retention AS (
    SELECT
        a.genre,
        COUNT(a.user_id) AS current_month_users,
        COUNT(b.user_id) AS retained_users
    FROM stats a
    LEFT JOIN stats b
        ON a.genre = b.genre
        AND a.user_id = b.user_id
        AND TO_DATE(b.month, 'YYYY-MM') = TO_DATE(a.month, 'YYYY-MM') + INTERVAL '1 month'
    GROUP BY a.genre
)
SELECT
    genre,
    current_month_users,
    retained_users,
    ROUND(retained_users * 100.0 / NULLIF(current_month_users, 0), 2) AS retention_rate
FROM retention
ORDER BY retention_rate DESC;

-- ----------------------------------------------------------------------------
-- Question 23 — Monthly Churn Rate (Users Who Didn’t Return Next Month)
-- 🎯 Task:
-- For each month, calculate how many users did NOT return in the following month.
-- 🗂 Tables Involved: watch_history(user_id, watch_date)
WITH stats AS (
    SELECT
        user_id,
        TO_CHAR(watch_date, 'YYYY-MM') AS month
    FROM watch_history
    GROUP BY user_id, TO_CHAR(watch_date, 'YYYY-MM')
),
returned AS (
    SELECT
        a.month,
        COUNT(a.user_id) AS total_users,
        COUNT(a.user_id) - COUNT(b.user_id) AS churned_users
    FROM stats a
    LEFT JOIN stats b
        ON a.user_id = b.user_id
        AND TO_DATE(b.month, 'YYYY-MM') = TO_DATE(a.month, 'YYYY-MM') + INTERVAL '1 month'
    GROUP BY a.month
)
SELECT
    month,
    total_users,
    churned_users,
    ROUND(churned_users * 100.0 / NULLIF(total_users, 0), 2) AS churn_rate
FROM returned
ORDER BY month;

-- ----------------------------------------------------------------------------
-- Question 25 — Calculate User Lifetime Value (LTV)
-- 🎯 Task:
-- Find each user’s total lifetime watch time and related metrics.
-- 🗂 Tables Involved: watch_history(user_id, watch_duration)
SELECT
    w.user_id,
    SUM(w.watch_duration) AS total_watch_time,
    ROUND(AVG(w.watch_duration), 2) AS avg_watch_per_content,
    COUNT(DISTINCT w.content_id) AS total_contents_watched
FROM watch_history w
GROUP BY w.user_id
ORDER BY total_watch_time DESC;

-- ----------------------------------------------------------------------------
-- Question 26 — Genre Popularity Over Time (Trend Analysis)
-- 🎯 Task:
-- For each genre, show monthly total watch time.
-- 🗂 Tables Involved: content(content_id, genre), watch_history(watch_date, watch_duration)
SELECT
    c.genre,
    TO_CHAR(w.watch_date, 'YYYY-MM') AS month,
    SUM(w.watch_duration) AS total_watch_time
FROM content c
JOIN watch_history w
    ON c.content_id = w.content_id
GROUP BY c.genre, TO_CHAR(w.watch_date, 'YYYY-MM')
ORDER BY c.genre, month;

-- ----------------------------------------------------------------------------
-- Question 27 — Month-on-Month Genre Growth Analysis
-- 🎯 Task:
-- For each genre calculate month-over-month growth rate in watch time.
-- 🗂 Tables Involved: content(content_id, genre), watch_history(watch_date, watch_duration)
WITH stats AS (
    SELECT
        c.genre,
        TO_CHAR(w.watch_date, 'YYYY-MM') AS month,
        SUM(w.watch_duration) AS total_watch_time,
        LAG(SUM(w.watch_duration)) OVER (PARTITION BY c.genre ORDER BY TO_CHAR(w.watch_date, 'YYYY-MM')) AS previous_month_watch_time
    FROM content c
    JOIN watch_history w
        ON c.content_id = w.content_id
    GROUP BY c.genre, TO_CHAR(w.watch_date, 'YYYY-MM')
)
SELECT
    genre,
    month,
    total_watch_time,
    previous_month_watch_time,
    ROUND((total_watch_time - previous_month_watch_time) * 100.0 / NULLIF(previous_month_watch_time, 0), 2) AS growth_rate_percentage
FROM stats;

-- ----------------------------------------------------------------------------
-- Question 28 — Find the Top 3 Genres per Month by Total Watch Time
-- 🎯 Task:
-- For every month, identify the top 3 genres based on total watch time.
-- 🗂 Tables Involved: content(content_id, genre), watch_history(user_id, content_id, watch_date, watch_duration)
WITH stats AS (
    SELECT
        c.genre,
        TO_CHAR(w.watch_date, 'YYYY-MM') AS month,
        SUM(w.watch_duration) AS total_watch_time,
        RANK() OVER (PARTITION BY TO_CHAR(w.watch_date, 'YYYY-MM') ORDER BY SUM(w.watch_duration) DESC) AS rank
    FROM content c
    JOIN watch_history w
        ON c.content_id = w.content_id
    GROUP BY c.genre, TO_CHAR(w.watch_date, 'YYYY-MM')
)
SELECT
    month,
    genre,
    total_watch_time,
    rank
FROM stats
WHERE rank <= 3
ORDER BY month, rank, genre;

-- ----------------------------------------------------------------------------
-- Question 30 — Find the Most Active Users Based on Feedback Count
-- 🎯 Task:
-- Identify the top 5 users who have given the most feedback.
-- 🗂 Tables Involved: users(user_id, region), feedback(user_id, content_id, rating)
SELECT
    u.user_id,
    u.region,
    COUNT(f.content_id) AS feedback_count
FROM users u
JOIN feedback f
    ON f.user_id = u.user_id
GROUP BY u.user_id, u.region
ORDER BY feedback_count DESC
LIMIT 5;

-- ----------------------------------------------------------------------------
-- Question 31 — Find Average Feedback Rating per Region
-- 🎯 Task:
-- Calculate the average feedback rating given by users from each region.
-- 🗂 Tables Involved: users(user_id, region), feedback(user_id, rating)
SELECT
    u.region,
    ROUND(AVG(f.rating), 2) AS avg_rating
FROM users u
JOIN feedback f
    ON u.user_id = f.user_id
GROUP BY u.region
ORDER BY avg_rating DESC;

-- ----------------------------------------------------------------------------
-- Question 32 — Identify the Highest Rated Content per Genre
-- 🎯 Task:
-- Find the top-rated content in each genre based on user feedback ratings.
-- 🗂 Tables Involved: feedback(user_id, content_id, rating), content(content_id, title, genre)
WITH genre_ratings AS (
    SELECT
        c.genre,
        c.title,
        ROUND(AVG(f.rating), 2) AS avg_user_rating,
        RANK() OVER (PARTITION BY c.genre ORDER BY AVG(f.rating) DESC) AS rnk
    FROM content c
    JOIN feedback f
        ON c.content_id = f.content_id
    GROUP BY c.genre, c.title
)
SELECT
    genre,
    title,
    avg_user_rating
FROM genre_ratings
WHERE rnk = 1
ORDER BY avg_user_rating DESC;

-- ----------------------------------------------------------------------------
-- Question 33 — Identify the Most Loved Content by Users
-- 🎯 Task:
-- Find the top 5 highest-rated content titles based on average user feedback rating.
-- 🗂 Tables Involved: content(content_id, title, genre), feedback(user_id, content_id, rating)
SELECT
    c.content_id,
    c.title,
    c.genre,
    ROUND(AVG(f.rating), 2) AS average_user_rating
FROM content c
JOIN feedback f
    ON c.content_id = f.content_id
GROUP BY c.content_id, c.title, c.genre
ORDER BY average_user_rating DESC
LIMIT 5;

-- ----------------------------------------------------------------------------
-- Question 34 — Identify Binge Watchers (Most Active Users)
-- 🎯 Task:
-- Find the top 10 users who have spent the maximum total watch time.
-- 🗂 Tables Involved: users(user_id, region), watch_history(user_id, watch_duration)
SELECT
    u.user_id,
    u.region,
    SUM(w.watch_duration) AS total_watch_time
FROM users u
JOIN watch_history w
    ON u.user_id = w.user_id
GROUP BY u.user_id, u.region
ORDER BY total_watch_time DESC
LIMIT 10;

-- ----------------------------------------------------------------------------
-- Question 35 — Find the Genre with the Highest Average Watch Time per User
-- 🎯 Task:
-- For each genre, calculate the average watch time per user.
-- 🗂 Tables Involved: content(content_id, genre), watch_history(user_id, content_id, watch_duration)
SELECT
    c.genre,
    ROUND(SUM(w.watch_duration) * 1.0 / COUNT(DISTINCT w.user_id), 2) AS avg_watch_time_per_user
FROM content c
JOIN watch_history w
    ON c.content_id = w.content_id
GROUP BY c.genre
ORDER BY avg_watch_time_per_user DESC;

-- ----------------------------------------------------------------------------
-- Question 36 — Identify the Most Active Users by Feedback
-- 🎯 Task:
-- Find the top 5 users who have submitted the most feedback entries.
-- 🗂 Tables Involved: users(user_id, signup_date, region), feedback(user_id, content_id, rating, feedback_date)
SELECT
    f.user_id,
    u.region,
    COUNT(f.content_id) AS total_feedbacks,
    MAX(f.feedback_date) AS last_feedback_date
FROM users u
JOIN feedback f
    ON u.user_id = f.user_id
GROUP BY f.user_id, u.region
ORDER BY total_feedbacks DESC
LIMIT 5;

-- ----------------------------------------------------------------------------
-- Question 38 — Analyze Correlation Between Ratings and Watch Duration
-- 🎯 Task:
-- Find whether higher-rated content (based on feedback) tends to have longer average watch durations.
-- 🗂 Tables Involved: content(content_id, title, genre), feedback(user_id, content_id, rating), watch_history(user_id, content_id, watch_duration)
SELECT
    c.title,
    c.genre,
    ROUND(AVG(f.rating), 2) AS avg_user_rating,
    ROUND(AVG(w.watch_duration), 2) AS avg_watch_duration
FROM content c
JOIN feedback f
    ON c.content_id = f.content_id
JOIN watch_history w
    ON c.content_id = w.content_id
GROUP BY c.title, c.genre
ORDER BY avg_user_rating DESC;

-- ----------------------------------------------------------------------------
-- Question 40 — Generate a Monthly OTT Performance Summary Dashboard
-- 🎯 Task:
-- Create a monthly report summarizing active users, total watch time, avg feedback rating, and new signups.
-- 🗂 Tables Involved: users(user_id, signup_date), watch_history(user_id, watch_date, watch_duration), feedback(user_id, feedback_date, rating)
WITH active_users AS (
    SELECT
        TO_CHAR(w.watch_date, 'YYYY-MM') AS month,
        COUNT(DISTINCT w.user_id) AS active_user_count,
        SUM(w.watch_duration) AS total_watch_time
    FROM watch_history w
    GROUP BY TO_CHAR(w.watch_date, 'YYYY-MM')
),
monthly_feedback AS (
    SELECT
        TO_CHAR(f.feedback_date, 'YYYY-MM') AS month,
        ROUND(AVG(f.rating), 2) AS avg_feedback_rating
    FROM feedback f
    GROUP BY TO_CHAR(f.feedback_date, 'YYYY-MM')
),
new_signups AS (
    SELECT
        TO_CHAR(u.signup_date, 'YYYY-MM') AS month,
        COUNT(u.user_id) AS new_users
    FROM users u
    GROUP BY TO_CHAR(u.signup_date, 'YYYY-MM')
)
SELECT
    COALESCE(a.month, b.month, c.month) AS month,
    a.active_user_count,
    a.total_watch_time,
    b.avg_feedback_rating,
    c.new_users
FROM active_users a
FULL JOIN monthly_feedback b
    ON a.month = b.month
FULL JOIN new_signups c
    ON COALESCE(a.month, b.month) = c.month
ORDER BY month;
