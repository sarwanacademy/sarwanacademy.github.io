-- Resumable AI book-exam generation jobs.
-- Jobs are accessed only by the authenticated admin Edge Function using service_role.

create table if not exists public.ai_book_exam_generation_jobs (
  id uuid primary key default gen_random_uuid(),
  created_by uuid not null references auth.users(id) on delete cascade,
  title text not null,
  source_filename text,
  source_text text not null,
  settings jsonb not null default '{}'::jsonb,
  questions jsonb not null default '[]'::jsonb,
  requested_count integer not null check (requested_count between 1 and 200),
  generated_count integer not null default 0 check (generated_count >= 0),
  status text not null default 'queued'
    check (status in ('queued','processing','completed','failed','cancelled')),
  last_error text,
  lease_token uuid,
  lease_until timestamptz,
  exam_id uuid,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint ai_book_exam_generation_jobs_count_check check (generated_count <= requested_count),
  constraint ai_book_exam_generation_jobs_questions_array check (jsonb_typeof(questions) = 'array')
);

create index if not exists ai_book_exam_generation_jobs_owner_status_idx
  on public.ai_book_exam_generation_jobs (created_by, status, created_at desc);

alter table public.ai_book_exam_generation_jobs enable row level security;
revoke all on table public.ai_book_exam_generation_jobs from anon, authenticated;
grant all on table public.ai_book_exam_generation_jobs to service_role;

alter table public.ai_book_exams
  add column if not exists generation_job_id uuid
  references public.ai_book_exam_generation_jobs(id) on delete set null;

create unique index if not exists ai_book_exams_generation_job_id_uidx
  on public.ai_book_exams (generation_job_id)
  where generation_job_id is not null;
