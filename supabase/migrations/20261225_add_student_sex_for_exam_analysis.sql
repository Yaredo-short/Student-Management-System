-- Hidase Lideta: optional student sex field for gender-disaggregated exam analysis.
-- Safe for existing records: the new column is nullable and no student rows are deleted or rewritten.
ALTER TABLE public.students
  ADD COLUMN IF NOT EXISTS sex text;

-- Accept only the values used by the registration form; NULL remains valid for legacy records.
DO $$
BEGIN
  IF NOT EXISTS (
    SELECT 1
    FROM pg_constraint
    WHERE conrelid = 'public.students'::regclass
      AND conname = 'students_sex_check'
  ) THEN
    ALTER TABLE public.students
      ADD CONSTRAINT students_sex_check
      CHECK (sex IS NULL OR sex IN ('M', 'F'));
  END IF;
END $$;

COMMENT ON COLUMN public.students.sex IS
  'Student sex for school reporting: M or F. NULL means not yet recorded.';
