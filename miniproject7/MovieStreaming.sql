CREATE TABLE movies (
  movie_id INT PRIMARY KEY,
  title VARCHAR(255),
  release_year INT,
  duration_minutes INT
);
CREATE TABLE genres (
  genre_id INT PRIMARY KEY,
  genre_name VARCHAR(100)
);
CREATE TABLE movie_genres (
  movie_id INT,
  genre_id INT,
  PRIMARY KEY (movie_id, genre_id),
  FOREIGN KEY (movie_id) REFERENCES movies(movie_id),
  FOREIGN KEY (genre_id) REFERENCES genres(genre_id)
);
CREATE TABLE users (
  user_id INT PRIMARY KEY,
  username VARCHAR(100),
  email VARCHAR(100)
);
CREATE TABLE subscriptions (
  subscription_id INT PRIMARY KEY,
  user_id INT,
  plan VARCHAR(50),
  start_date DATE,
  end_date DATE,
  FOREIGN KEY (user_id) REFERENCES users(user_id)
);
CREATE TABLE watch_history (
  watch_id INT PRIMARY KEY,
  user_id INT,
  movie_id INT,
  watch_date DATE,
  watch_duration INT,
  FOREIGN KEY (user_id) REFERENCES users(user_id),
  FOREIGN KEY (movie_id) REFERENCES movies(movie_id)
);
CREATE INDEX idx_movie_id ON watch_history(movie_id);
CREATE INDEX idx_user_id ON watch_history(user_id);
CREATE INDEX idx_watch_date ON watch_history(watch_date);
EXPLAIN
SELECT user_id, SUM(watch_duration) AS total_watch_time
FROM watch_history
GROUP BY user_id;
SELECT user_id, COUNT(*) AS movies_watched
FROM watch_history
WHERE YEARWEEK(watch_date, 1) = YEARWEEK(CURDATE(), 1)
GROUP BY user_id
ORDER BY movies_watched DESC
LIMIT 1;
CREATE TABLE user_engagement_monthly (
  user_id INT,
  month_year VARCHAR(7),
  total_movies_watched INT,
  total_watch_minutes INT,
  PRIMARY KEY (user_id, month_year)
);
INSERT INTO user_engagement_monthly (user_id, month_year, total_movies_watched, total_watch_minutes)
SELECT 
  user_id,
  DATE_FORMAT(watch_date, '%Y-%m') AS month_year,
  COUNT(*) AS total_movies,
  SUM(watch_duration) AS total_minutes
FROM watch_history
GROUP BY user_id, month_year;
SELECT m.movie_id, m.title, COUNT(*) AS views
FROM watch_history w
JOIN movies m ON w.movie_id = m.movie_id
GROUP BY m.movie_id, m.title
ORDER BY views DESC
LIMIT 10;
