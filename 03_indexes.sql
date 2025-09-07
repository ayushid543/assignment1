-- Subreddits
CREATE INDEX IF NOT EXISTS idx_subreddits_id ON subreddits(id);
CREATE INDEX IF NOT EXISTS idx_subreddits_display_name ON subreddits(display_name);

-- Authors
CREATE INDEX IF NOT EXISTS idx_authors_name ON authors(name);

-- Submissions
CREATE INDEX IF NOT EXISTS idx_submissions_name ON submissions(name);
CREATE INDEX IF NOT EXISTS idx_submissions_subreddit_id ON submissions(subreddit_id);
CREATE INDEX IF NOT EXISTS idx_submissions_author ON submissions(author);

-- Comments
CREATE INDEX IF NOT EXISTS idx_comments_name ON comments(name);
CREATE INDEX IF NOT EXISTS idx_comments_subreddit_id ON comments(subreddit_id);
CREATE INDEX IF NOT EXISTS idx_comments_author ON comments(author);
CREATE INDEX IF NOT EXISTS idx_comments_link_id ON comments(link_id);
CREATE INDEX IF NOT EXISTS idx_comments_parent_id ON comments(parent_id); -- mixed t1_/t3_
