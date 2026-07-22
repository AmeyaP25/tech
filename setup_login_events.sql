-- Run once in Supabase Dashboard → SQL Editor (project: tclvgfifeaxiprybfldi)
-- Parent login tracking for admin notifications

create table if not exists public.login_events (
  id uuid primary key default gen_random_uuid(),
  user_id uuid references auth.users(id) on delete set null,
  email text,
  full_name text,
  role text default 'parent',
  created_at timestamptz not null default now()
);

create index if not exists login_events_created_at_idx
  on public.login_events (created_at desc);

alter table public.login_events enable row level security;

-- App uses the service role key (bypasses RLS). Keep table locked down for anon/auth clients.
drop policy if exists "No public access login_events" on public.login_events;
create policy "No public access login_events"
  on public.login_events
  for all
  to anon, authenticated
  using (false)
  with check (false);

-- Live admin toasts
do $$
begin
  alter publication supabase_realtime add table public.login_events;
exception
  when duplicate_object then null;
  when others then null;
end $$;
