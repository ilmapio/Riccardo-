create table public.admin_bonus_grants (
 id uuid primary key default gen_random_uuid(), recipient uuid not null references auth.users(id), administrator uuid not null references auth.users(id), amount bigint not null check(amount>0), reason text not null check(length(trim(reason))>0), created_at timestamptz not null default now()
);
alter table public.admin_bonus_grants enable row level security;
revoke all on public.admin_bonus_grants from anon, authenticated;
grant select on public.admin_bonus_grants to authenticated;
create policy admin_bonus_read on public.admin_bonus_grants for select to authenticated using ((select auth.jwt()->'app_metadata'->>'role')='admin');
-- Wallet integration must be verified against the existing wallet schema before enabling grants.
