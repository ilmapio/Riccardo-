create table public.live_chat_state (id boolean primary key default true check(id), is_open boolean not null default false);
insert into public.live_chat_state default values;
alter table public.live_chat_state enable row level security;
grant select on public.live_chat_state to anon,authenticated;
grant update(is_open) on public.live_chat_state to authenticated;
create policy chat_state_read on public.live_chat_state for select using(true);
create policy chat_state_admin on public.live_chat_state for update to authenticated using ((select auth.jwt()->'app_metadata'->>'role')='admin') with check ((select auth.jwt()->'app_metadata'->>'role')='admin');
create table public.live_chat_messages(id bigint generated always as identity primary key, sender uuid not null default auth.uid(), body text not null check(length(trim(body)) between 1 and 2000), created_at timestamptz not null default now());
alter table public.live_chat_messages enable row level security;
grant select,insert on public.live_chat_messages to authenticated;
create policy chat_read on public.live_chat_messages for select to authenticated using ((select auth.jwt()->'app_metadata'->>'role')='admin' or exists(select 1 from public.live_chat_state where is_open));
create policy chat_send on public.live_chat_messages for insert to authenticated with check(sender=(select auth.uid()) and exists(select 1 from public.live_chat_state where is_open));
-- Presence must be wired to authenticated realtime channels and a separate anonymous site presence mechanism.
-- Moderation, rate limiting, retention and realtime access must be implemented and tested before deployment.
