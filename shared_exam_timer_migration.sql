-- Shared scheduling and per-question timer support for both exam systems.
alter table public.exams
  add column if not exists question_interval_seconds integer not null default 0
  check (question_interval_seconds between 0 and 3600);

create table if not exists public.ai_book_exam_sessions (
  id uuid primary key default gen_random_uuid(),
  exam_id uuid not null references public.ai_book_exams(id) on delete cascade,
  student_id uuid not null references auth.users(id) on delete cascade,
  started_at timestamptz not null default now(),
  submitted_at timestamptz,
  unique (exam_id, student_id)
);

alter table public.ai_book_exam_sessions enable row level security;
revoke all on public.ai_book_exam_sessions from anon, authenticated;
grant select, insert, update, delete on public.ai_book_exam_sessions to service_role;
grant select, insert, update, delete on public.ai_book_exams to service_role;
