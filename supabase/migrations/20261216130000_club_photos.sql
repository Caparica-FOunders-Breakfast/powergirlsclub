-- Club feed photos: a member can add one photo to their own post, when they
-- share a workout or later from the post's "..." menu.
--
-- Photos live in the private storage bucket "club-photos" under
-- "<user id>/<random>.jpg". Only signed-in members can read them (the app asks
-- for short-lived signed links), and members can only add or delete files in
-- their own folder. The app shrinks photos to 1600px JPEG before upload, which
-- also drops location data (EXIF). Hidden posts don't show their photo because
-- club_feed never returns hidden posts.
-- Idempotent: safe to run again.

-- ── Column ─────────────────────────────────────────────────────────────────
ALTER TABLE public.feed_posts ADD COLUMN IF NOT EXISTS photo_path text;
ALTER TABLE public.feed_posts DROP CONSTRAINT IF EXISTS feed_posts_photo_path_own;
ALTER TABLE public.feed_posts ADD CONSTRAINT feed_posts_photo_path_own
  CHECK (photo_path IS NULL OR (photo_path ~ '^[0-9a-f-]{36}/[A-Za-z0-9_-]+\.(jpg|jpeg|png|webp)$'
                                AND split_part(photo_path, '/', 1) = user_id::text));

-- ── Storage bucket + policies ──────────────────────────────────────────────
INSERT INTO storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
VALUES ('club-photos', 'club-photos', false, 5242880, ARRAY['image/jpeg', 'image/png', 'image/webp'])
ON CONFLICT (id) DO UPDATE SET public = false, file_size_limit = EXCLUDED.file_size_limit, allowed_mime_types = EXCLUDED.allowed_mime_types;

DROP POLICY IF EXISTS "club_photos_read" ON storage.objects;
CREATE POLICY "club_photos_read" ON storage.objects FOR SELECT TO authenticated
  USING (bucket_id = 'club-photos');
DROP POLICY IF EXISTS "club_photos_own_insert" ON storage.objects;
CREATE POLICY "club_photos_own_insert" ON storage.objects FOR INSERT TO authenticated
  WITH CHECK (bucket_id = 'club-photos' AND (storage.foldername(name))[1] = auth.uid()::text);
DROP POLICY IF EXISTS "club_photos_own_delete" ON storage.objects;
CREATE POLICY "club_photos_own_delete" ON storage.objects FOR DELETE TO authenticated
  USING (bucket_id = 'club-photos' AND ((storage.foldername(name))[1] = auth.uid()::text OR public.has_role(auth.uid(), 'admin')));

-- ── Add / change / remove the photo on your own post ───────────────────────
-- Members can't UPDATE feed_posts directly (only admins can, to hide posts),
-- so this function changes photo_path and nothing else.
CREATE OR REPLACE FUNCTION public.club_set_post_photo(_post_id uuid, _photo_path text)
RETURNS void
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
BEGIN
  IF auth.uid() IS NULL THEN RAISE EXCEPTION 'not signed in'; END IF;
  UPDATE public.feed_posts SET photo_path = _photo_path
  WHERE id = _post_id AND user_id = auth.uid();
  IF NOT FOUND THEN RAISE EXCEPTION 'post not found'; END IF;
END;
$$;
REVOKE ALL ON FUNCTION public.club_set_post_photo(uuid, text) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.club_set_post_photo(uuid, text) TO authenticated;

-- ── club_feed: same as before, plus photo_path ─────────────────────────────
DROP FUNCTION IF EXISTS public.club_feed(timestamptz, integer, boolean);
CREATE OR REPLACE FUNCTION public.club_feed(_before timestamptz DEFAULT NULL, _limit integer DEFAULT 20, _bests_only boolean DEFAULT false)
RETURNS TABLE (
  id uuid,
  created_at timestamptz,
  kind text,
  day_name text,
  week_number integer,
  readiness text,
  show_weights boolean,
  note text,
  payload jsonb,
  has_best boolean,
  author_name text,
  author_color text,
  cheer_count integer,
  cheered boolean,
  is_mine boolean,
  photo_path text
)
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = public
AS $$
  SELECT
    p.id, p.created_at, p.kind, p.day_name, p.week_number, p.readiness, p.show_weights, p.note,
    CASE WHEN p.show_weights OR p.user_id = auth.uid() THEN p.payload ELSE public.club_strip_weights(p.payload) END,
    p.has_best,
    public.club_first_name(pr.display_name),
    COALESCE(pr.avatar_color, '#E8308C'),
    (SELECT count(*)::int FROM public.feed_cheers c WHERE c.post_id = p.id),
    EXISTS (SELECT 1 FROM public.feed_cheers c WHERE c.post_id = p.id AND c.user_id = auth.uid()),
    p.user_id = auth.uid(),
    p.photo_path
  FROM public.feed_posts p
  LEFT JOIN public.profiles pr ON pr.user_id = p.user_id
  WHERE auth.uid() IS NOT NULL
    AND NOT p.hidden
    AND (_before IS NULL OR p.created_at < _before)
    AND (NOT _bests_only OR p.has_best)
  ORDER BY p.created_at DESC, p.id DESC
  LIMIT LEAST(GREATEST(COALESCE(_limit, 20), 1), 50)
$$;
REVOKE ALL ON FUNCTION public.club_feed(timestamptz, integer, boolean) FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.club_feed(timestamptz, integer, boolean) TO authenticated;
