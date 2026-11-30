-- Run this in the Supabase SQL Editor for the current anonymous TrueReceipt app.
-- It fixes the HTTP 42501 permission-denied error for public table access.

GRANT USAGE ON SCHEMA public TO anon;
GRANT SELECT, INSERT, UPDATE, DELETE
  ON public.receipts, public.detection_results
  TO anon;

ALTER TABLE public.receipts ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.detection_results ENABLE ROW LEVEL SECURITY;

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

