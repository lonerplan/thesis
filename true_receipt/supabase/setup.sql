-- Run this after the original TrueReceipt tables have been created.
-- Receipt rows and image objects are private to the signed-in user.

ALTER TABLE public.profiles
  ADD COLUMN IF NOT EXISTS user_id UUID REFERENCES auth.users(id) ON DELETE CASCADE;

ALTER TABLE public.receipts
  ADD COLUMN IF NOT EXISTS user_id UUID REFERENCES auth.users(id) ON DELETE CASCADE;

CREATE UNIQUE INDEX IF NOT EXISTS profiles_user_id_key
  ON public.profiles(user_id);

CREATE INDEX IF NOT EXISTS receipts_user_id_uploaded_at_idx
  ON public.receipts(user_id, uploaded_at DESC);

ALTER TABLE public.receipts ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.detection_results ENABLE ROW LEVEL SECURITY;
ALTER TABLE storage.objects ENABLE ROW LEVEL SECURITY;

CREATE OR REPLACE FUNCTION public.handle_new_auth_user()
RETURNS TRIGGER
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = ''
AS $$
BEGIN
  INSERT INTO public.profiles (user_id, full_name, email)
  VALUES (
    NEW.id,
    COALESCE(NULLIF(NEW.raw_user_meta_data ->> 'full_name', ''), ''),
    NEW.email
  )
  ON CONFLICT (user_id) DO UPDATE
  SET full_name = EXCLUDED.full_name,
      email = EXCLUDED.email;

  RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS on_auth_user_created ON auth.users;
CREATE TRIGGER on_auth_user_created
  AFTER INSERT ON auth.users
  FOR EACH ROW EXECUTE FUNCTION public.handle_new_auth_user();
REVOKE ALL ON FUNCTION public.handle_new_auth_user()
  FROM PUBLIC, anon, authenticated;

GRANT USAGE ON SCHEMA public TO authenticated;
GRANT SELECT, INSERT, UPDATE, DELETE
  ON public.profiles, public.receipts, public.detection_results
  TO authenticated;

DROP POLICY IF EXISTS "Users can view their own profile" ON public.profiles;
CREATE POLICY "Users can view their own profile"
  ON public.profiles FOR SELECT TO authenticated
  USING (user_id = (SELECT auth.uid()));

DROP POLICY IF EXISTS "Users can update their own profile" ON public.profiles;
CREATE POLICY "Users can update their own profile"
  ON public.profiles FOR UPDATE TO authenticated
  USING (user_id = (SELECT auth.uid()))
  WITH CHECK (user_id = (SELECT auth.uid()));

DROP POLICY IF EXISTS "Users can view their own receipts" ON public.receipts;
CREATE POLICY "Users can view their own receipts"
  ON public.receipts FOR SELECT TO authenticated
  USING (user_id = (SELECT auth.uid()));

DROP POLICY IF EXISTS "Users can insert their own receipts" ON public.receipts;
CREATE POLICY "Users can insert their own receipts"
  ON public.receipts FOR INSERT TO authenticated
  WITH CHECK (user_id = (SELECT auth.uid()));

DROP POLICY IF EXISTS "Users can update their own receipts" ON public.receipts;
CREATE POLICY "Users can update their own receipts"
  ON public.receipts FOR UPDATE TO authenticated
  USING (user_id = (SELECT auth.uid()))
  WITH CHECK (user_id = (SELECT auth.uid()));

DROP POLICY IF EXISTS "Users can delete their own receipts" ON public.receipts;
CREATE POLICY "Users can delete their own receipts"
  ON public.receipts FOR DELETE TO authenticated
  USING (user_id = (SELECT auth.uid()));

DROP POLICY IF EXISTS "Users can view results for their receipts" ON public.detection_results;
CREATE POLICY "Users can view results for their receipts"
  ON public.detection_results FOR SELECT TO authenticated
  USING (
    EXISTS (
      SELECT 1
      FROM public.receipts
      WHERE receipts.id = detection_results.receipt_id
        AND receipts.user_id = (SELECT auth.uid())
    )
  );

DROP POLICY IF EXISTS "Users can insert results for their receipts" ON public.detection_results;
CREATE POLICY "Users can insert results for their receipts"
  ON public.detection_results FOR INSERT TO authenticated
  WITH CHECK (
    EXISTS (
      SELECT 1
      FROM public.receipts
      WHERE receipts.id = detection_results.receipt_id
        AND receipts.user_id = (SELECT auth.uid())
    )
  );

DROP POLICY IF EXISTS "Users can update results for their receipts" ON public.detection_results;
CREATE POLICY "Users can update results for their receipts"
  ON public.detection_results FOR UPDATE TO authenticated
  USING (
    EXISTS (
      SELECT 1
      FROM public.receipts
      WHERE receipts.id = detection_results.receipt_id
        AND receipts.user_id = (SELECT auth.uid())
    )
  )
  WITH CHECK (
    EXISTS (
      SELECT 1
      FROM public.receipts
      WHERE receipts.id = detection_results.receipt_id
        AND receipts.user_id = (SELECT auth.uid())
    )
  );

DROP POLICY IF EXISTS "Users can delete results for their receipts" ON public.detection_results;
CREATE POLICY "Users can delete results for their receipts"
  ON public.detection_results FOR DELETE TO authenticated
  USING (
    EXISTS (
      SELECT 1
      FROM public.receipts
      WHERE receipts.id = detection_results.receipt_id
        AND receipts.user_id = (SELECT auth.uid())
    )
  );

INSERT INTO storage.buckets (id, name, public)
VALUES ('receipts', 'receipts', FALSE)
ON CONFLICT (id) DO UPDATE SET public = FALSE;

GRANT USAGE ON SCHEMA storage TO authenticated;
GRANT SELECT, INSERT, UPDATE, DELETE ON storage.objects TO authenticated;

DROP POLICY IF EXISTS "Users can view their receipt images" ON storage.objects;
CREATE POLICY "Users can view their receipt images"
  ON storage.objects FOR SELECT TO authenticated
  USING (
    bucket_id = 'receipts'
    AND (storage.foldername(name))[1] = (SELECT auth.uid())::TEXT
  );

DROP POLICY IF EXISTS "Users can upload their receipt images" ON storage.objects;
CREATE POLICY "Users can upload their receipt images"
  ON storage.objects FOR INSERT TO authenticated
  WITH CHECK (
    bucket_id = 'receipts'
    AND (storage.foldername(name))[1] = (SELECT auth.uid())::TEXT
  );

DROP POLICY IF EXISTS "Users can update their receipt images" ON storage.objects;
CREATE POLICY "Users can update their receipt images"
  ON storage.objects FOR UPDATE TO authenticated
  USING (
    bucket_id = 'receipts'
    AND (storage.foldername(name))[1] = (SELECT auth.uid())::TEXT
  )
  WITH CHECK (
    bucket_id = 'receipts'
    AND (storage.foldername(name))[1] = (SELECT auth.uid())::TEXT
  );

DROP POLICY IF EXISTS "Users can delete their receipt images" ON storage.objects;
CREATE POLICY "Users can delete their receipt images"
  ON storage.objects FOR DELETE TO authenticated
  USING (
    bucket_id = 'receipts'
    AND (storage.foldername(name))[1] = (SELECT auth.uid())::TEXT
  );

-- Anonymous application access. This app does not require Supabase Auth.
GRANT USAGE ON SCHEMA public TO anon;
GRANT SELECT, INSERT, UPDATE, DELETE
  ON public.receipts, public.detection_results
  TO anon;

DROP POLICY IF EXISTS "Anonymous users can view receipts" ON public.receipts;
CREATE POLICY "Anonymous users can view receipts"
  ON public.receipts FOR SELECT TO anon USING (TRUE);

DROP POLICY IF EXISTS "Anonymous users can insert receipts" ON public.receipts;
CREATE POLICY "Anonymous users can insert receipts"
  ON public.receipts FOR INSERT TO anon WITH CHECK (TRUE);

DROP POLICY IF EXISTS "Anonymous users can update receipts" ON public.receipts;
CREATE POLICY "Anonymous users can update receipts"
  ON public.receipts FOR UPDATE TO anon
  USING (TRUE)
  WITH CHECK (TRUE);

DROP POLICY IF EXISTS "Anonymous users can delete receipts" ON public.receipts;
CREATE POLICY "Anonymous users can delete receipts"
  ON public.receipts FOR DELETE TO anon USING (TRUE);

DROP POLICY IF EXISTS "Anonymous users can view detection results" ON public.detection_results;
CREATE POLICY "Anonymous users can view detection results"
  ON public.detection_results FOR SELECT TO anon USING (TRUE);

DROP POLICY IF EXISTS "Anonymous users can insert detection results" ON public.detection_results;
CREATE POLICY "Anonymous users can insert detection results"
  ON public.detection_results FOR INSERT TO anon WITH CHECK (TRUE);

DROP POLICY IF EXISTS "Anonymous users can update detection results" ON public.detection_results;
CREATE POLICY "Anonymous users can update detection results"
  ON public.detection_results FOR UPDATE TO anon
  USING (TRUE)
  WITH CHECK (TRUE);

DROP POLICY IF EXISTS "Anonymous users can delete detection results" ON public.detection_results;
CREATE POLICY "Anonymous users can delete detection results"
  ON public.detection_results FOR DELETE TO anon USING (TRUE);

GRANT USAGE ON SCHEMA storage TO anon;
GRANT SELECT, INSERT, UPDATE, DELETE ON storage.objects TO anon;

DROP POLICY IF EXISTS "Anonymous users can view receipt images" ON storage.objects;
CREATE POLICY "Anonymous users can view receipt images"
  ON storage.objects FOR SELECT TO anon
  USING (bucket_id = 'receipts');

DROP POLICY IF EXISTS "Anonymous users can upload receipt images" ON storage.objects;
CREATE POLICY "Anonymous users can upload receipt images"
  ON storage.objects FOR INSERT TO anon
  WITH CHECK (bucket_id = 'receipts');

DROP POLICY IF EXISTS "Anonymous users can update receipt images" ON storage.objects;
CREATE POLICY "Anonymous users can update receipt images"
  ON storage.objects FOR UPDATE TO anon
  USING (bucket_id = 'receipts')
  WITH CHECK (bucket_id = 'receipts');

DROP POLICY IF EXISTS "Anonymous users can delete receipt images" ON storage.objects;
CREATE POLICY "Anonymous users can delete receipt images"
  ON storage.objects FOR DELETE TO anon
  USING (bucket_id = 'receipts');
