create table public.youth_assessments (
 id uuid primary key default gen_random_uuid(), user_id uuid not null references auth.users(id), first_name text not null, last_name text not null, city text not null, age integer not null check(age between 5 and 21), position text not null, team text not null, league text not null, email text not null, video_path text not null unique, consent boolean not null check(consent), created_at timestamptz not null default now(), reviewed boolean not null default false, verified_duration_seconds numeric check(verified_duration_seconds > 0 and verified_duration_seconds <= 600)
);
alter table public.youth_assessments enable row level security;
revoke all on public.youth_assessments from anon, authenticated;
grant select on public.youth_assessments to authenticated;
grant update(reviewed) on public.youth_assessments to authenticated;
create policy youth_admin_read on public.youth_assessments for select to authenticated using ((select auth.jwt()->'app_metadata'->>'role')='admin' and verified_duration_seconds is not null);
create policy youth_admin_review on public.youth_assessments for update to authenticated using ((select auth.jwt()->'app_metadata'->>'role')='admin' and verified_duration_seconds is not null) with check ((select auth.jwt()->'app_metadata'->>'role')='admin' and verified_duration_seconds is not null);
-- Submission and duration verification must be performed by a trusted server worker; no direct client insert.
