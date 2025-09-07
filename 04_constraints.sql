-- 0) Clean up in case constraints already exist (safe to rerun)
ALTER TABLE IF EXISTS submissions DROP CONSTRAINT IF EXISTS fk_submissions_subreddit;
ALTER TABLE IF EXISTS submissions DROP CONSTRAINT IF EXISTS fk_submissions_author;
ALTER TABLE IF EXISTS comments    DROP CONSTRAINT IF EXISTS fk_comments_subreddit;
ALTER TABLE IF EXISTS comments    DROP CONSTRAINT IF EXISTS fk_comments_author;
ALTER TABLE IF EXISTS comments    DROP CONSTRAINT IF EXISTS fk_comments_link_submission;

-- 1) Foreign keys (create as NOT VALID for speed)
-- submissions.subreddit_id -> subreddits.name
ALTER TABLE submissions
  ADD CONSTRAINT fk_submissions_subreddit
  FOREIGN KEY (subreddit_id) REFERENCES subreddits(name) NOT VALID;

-- submissions.author -> authors.name
ALTER TABLE submissions
  ADD CONSTRAINT fk_submissions_author
  FOREIGN KEY (author) REFERENCES authors(name) NOT VALID;

-- comments.subreddit_id -> subreddits.name
ALTER TABLE comments
  ADD CONSTRAINT fk_comments_subreddit
  FOREIGN KEY (subreddit_id) REFERENCES subreddits(name) NOT VALID;

-- comments.author -> authors.name
ALTER TABLE comments
  ADD CONSTRAINT fk_comments_author
  FOREIGN KEY (author) REFERENCES authors(name) NOT VALID;

-- comments.link_id (t3_*) -> submissions.name
ALTER TABLE comments
  ADD CONSTRAINT fk_comments_link_submission
  FOREIGN KEY (link_id) REFERENCES submissions(name) NOT VALID;

-- NOTE: parent_id can be t1_* (comment) OR t3_* (submission); cannot enforce both with one FK.
-- We keep it indexed in 03_indexes.sql for application use.

-- 2) VALIDATE only the constraints we want (Option A keeps link FK NOT VALID)
ALTER TABLE submissions VALIDATE CONSTRAINT fk_submissions_subreddit;
ALTER TABLE submissions VALIDATE CONSTRAINT fk_submissions_author;
ALTER TABLE comments    VALIDATE CONSTRAINT fk_comments_subreddit;
ALTER TABLE comments    VALIDATE CONSTRAINT fk_comments_author;
-- Intentionally NOT validating:
-- ALTER TABLE comments    VALIDATE CONSTRAINT fk_comments_link_submission;
