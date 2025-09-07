-- helper: text->boolean
CREATE OR REPLACE FUNCTION _tobool(t text)
RETURNS boolean LANGUAGE sql IMMUTABLE AS $$
  SELECT CASE
           WHEN t IS NULL OR btrim(t) = '' THEN NULL
           WHEN lower(t) IN ('t','true','1','yes','y') THEN TRUE
           WHEN lower(t) IN ('f','false','0','no','n') THEN FALSE
           ELSE NULL
         END
$$;

-- helper: text->bigint
CREATE OR REPLACE FUNCTION _tobigint(t text)
RETURNS bigint LANGUAGE sql IMMUTABLE AS $$
  SELECT CASE WHEN t IS NULL OR btrim(t) = '' THEN NULL ELSE t::bigint END
$$;

-- SUBREDDITS
INSERT INTO subreddits (
  banner_background_image, created_utc, description, display_name, header_img,
  hide_ads, id, over_18, public_description, retrieved_utc, name, subreddit_type,
  subscribers, title, whitelist_status
)
SELECT
  NULLIF(banner_background_image,''),
  _tobigint(created_utc),
  NULLIF(description,''),
  NULLIF(display_name,''),
  NULLIF(header_img,''),
  _tobool(hide_ads),
  NULLIF(id,''),
  _tobool(over_18),
  NULLIF(public_description,''),
  _tobigint(retrieved_utc),
  name, -- required
  NULLIF(subreddit_type,''),
  _tobigint(subscribers),
  NULLIF(title,''),
  NULLIF(whitelist_status,'')
FROM staging_subreddits;

-- AUTHORS
INSERT INTO authors (
  id, retrieved_on, name, created_utc, link_karma, comment_karma,
  profile_img, profile_color, profile_over_18
)
SELECT
  id,
  _tobigint(retrieved_on),
  NULLIF(name,''),
  _tobigint(created_utc),
  _tobigint(link_karma),
  _tobigint(comment_karma),
  NULLIF(profile_img,''),
  NULLIF(profile_color,''),
  _tobool(profile_over_18)
FROM staging_authors;

-- SUBMISSIONS
INSERT INTO submissions (
  downs, url, id, edited, num_reports, created_utc, name, title, author,
  permalink, num_comments, likes, subreddit_id, ups
)
SELECT
  _tobigint(downs),
  NULLIF(url,''),
  id,
  _tobool(edited),
  _tobigint(num_reports),
  _tobigint(created_utc),
  name,
  NULLIF(title,''),
  NULLIF(author,''),
  NULLIF(permalink,''),
  _tobigint(num_comments),
  NULLIF(likes,''),
  subreddit_id,
  _tobigint(ups)
FROM staging_submissions;

-- COMMENTS
INSERT INTO comments (
  distinguished, downs, created_utc, controversiality, edited, gilded,
  author_flair_css_class, id, author, retrieved_on, score_hidden, subreddit_id,
  score, name, author_flair_text, link_id, archived, ups, parent_id, subreddit, body
)
SELECT
  NULLIF(distinguished,''),
  _tobigint(downs),
  _tobigint(created_utc),
  _tobigint(controversiality),
  _tobool(edited),
  _tobigint(gilded),
  NULLIF(author_flair_css_class,''),
  id,
  NULLIF(author,''),
  _tobigint(retrieved_on),
  _tobool(score_hidden),
  subreddit_id,
  _tobigint(score),
  name,
  NULLIF(author_flair_text,''),
  link_id,
  _tobool(archived),
  _tobigint(ups),
  NULLIF(parent_id,''),
  NULLIF(subreddit,''),
  NULLIF(body,'')
FROM staging_comments;

-- (Optional) Clean up staging to free space:
-- DROP TABLE staging_submissions;
-- DROP TABLE staging_comments;
-- DROP TABLE staging_authors;
-- DROP TABLE staging_subreddits;
