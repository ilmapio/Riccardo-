-- Apply after youth-assessments.sql in development only.
create table public.youth_customers (
 id uuid primary key default gen_random_uuid(),
 owner_id uuid not null references auth.users(id),
 serial_number bigint generated always as identity unique,
 customer_code text generated always as ('SE-' || lpad(serial_number::text, greatest(6,length(serial_number::text)), '0')) stored unique
);
alter table public.youth_customers enable row level security;
revoke all on public.youth_customers from anon, authenticated;
grant select on public.youth_customers to authenticated;
create policy youth_customer_read on public.youth_customers for select to authenticated using (owner_id=(select auth.uid()) or (select auth.jwt()->'app_metadata'->>'role')='admin');
alter table public.youth_assessments add column customer_code text references public.youth_customers(customer_code);
-- Trusted submission worker must resolve or create the individual player record,
-- verify ownership and reuse its code on subsequent assessments.
-- Separate players under one guardian account must have distinct records.
