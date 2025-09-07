-- STAGING (all text to keep ingest robust)
DROP TABLE IF EXISTS staging_submissions;
DROP TABLE IF EXISTS staging_comments;
DROP TABLE IF EXISTS staging_authors;
DROP TABLE IF EXISTS staging_subreddits;

CREATE TABLE staging_submissions (
  downs text, url text, id text, edited text, num_reports text, created_utc text, name text,
  title text, author text, permalink text, num_comments text, likes text, subreddit_id text, ups text
);

CREATE TABLE staging_comments (
  distinguished text, downs text, created_utc text, controversiality text, edited text,
  gilded text, author_flair_css_class text, id text, author text, retrieved_on text,
  score_hidden text, subreddit_id text, score text, name text, author_flair_text text,
  link_id text, archived text, ups text, parent_id text, subreddit text, body text
);

CREATE TABLE staging_authors (
  id text, retrieved_on text, name text, created_utc text,
  link_karma text, comment_karma text, profile_img text,
  profile_color text, profile_over_18 text
);

CREATE TABLE staging_subreddits (
  banner_background_image text, created_utc text, description text, display_name text,
  header_img text, hide_ads text, id text, over_18 text, public_description text,
  retrieved_utc text, name text, subreddit_type text, subscribers text, title text,
  whitelist_status text
);

-- FINAL TABLES (typed)
DROP TABLE IF EXISTS subreddits CASCADE;
DROP TABLE IF EXISTS authors CASCADE;
DROP TABLE IF EXISTS submissions CASCADE;
DROP TABLE IF EXISTS comments CASCADE;

-- Note: In the stripped dataset, references use "t5_*" style. We treat subreddits.name as the PK.
CREATE TABLE subreddits (
  banner_background_image text,
  created_utc bigint,
  description text,
  display_name text,
  header_img text,
  hide_ads boolean,
  id text,                   -- short base id like "vf2"
  over_18 boolean,
  public_description text,
  retrieved_utc bigint,
  name text PRIMARY KEY,     -- "t5_*" id used across other tables
  subreddit_type text,
  subscribers bigint,
  title text,
  whitelist_status text
);

-- Authors: both "id" (t2_*) and "name" are present. We'll PK on id and enforce unique(name).
CREATE TABLE authors (
  id text PRIMARY KEY,       -- "t2_*"
  retrieved_on bigint,
  name text UNIQUE,
  created_utc bigint,
  link_karma bigint,
  comment_karma bigint,
  profile_img text,
  profile_color text,
  profile_over_18 boolean
);

-- Submissions: PK on bare "id"; also unique on "name" (t3_*). FK to subreddit by name; author by name.
CREATE TABLE submissions (
  downs bigint,
  url text,
  id text PRIMARY KEY,       -- bare id like "iemqy"
  edited boolean,
  num_reports bigint,
  created_utc bigint,
  name text UNIQUE,          -- "t3_*"
  title text,
  author text,               -- references authors.name
  permalink text,
  num_comments bigint,
  likes text,
  subreddit_id text,         -- references subreddits.name (t5_*)
  ups bigint
);

-- Comments: PK on bare "id"; unique on "name" (t1_*). FK to subreddit by name; link_id -> submissions.name.
-- parent_id mixes t1_* (comment) & t3_* (submission), so we index it but do not hard-FK (can’t be dual-typed).
CREATE TABLE comments (
  distinguished text,
  downs bigint,
  created_utc bigint,
  controversiality bigint,
  edited boolean,
  gilded bigint,
  author_flair_css_class text,
  id text PRIMARY KEY,       -- "c22x4aq"
  author text,               -- references authors.name
  retrieved_on bigint,
  score_hidden boolean,
  subreddit_id text,         -- references subreddits.name
  score bigint,
  name text UNIQUE,          -- "t1_*"
  author_flair_text text,
  link_id text,              -- "t3_*" -> submissions.name
  archived boolean,
  ups bigint,
  parent_id text,            -- "t1_*" or "t3_*"
  subreddit text,
  body text
);
