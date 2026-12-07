-- Mindoro — apply once in Supabase SQL editor or via supabase db push.

create extension if not exists "pgcrypto";

create table if not exists public.users (
  id uuid primary key references auth.users (id) on delete cascade,
  email text,
  theme text not null default 'dark'
    check (theme in ('dark', 'light', 'girly')),
  gender text,
  onboarding_completed boolean not null default false,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.tasks (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.users (id) on delete cascade,
  title text not null,
  completed boolean not null default false,
  expected_rounds int not null default 1 check (expected_rounds > 0),
  completed_rounds int not null default 0 check (completed_rounds >= 0),
  color_hex text,
  created_at timestamptz not null default now()
);

create index if not exists tasks_user_id_idx on public.tasks (user_id);
create index if not exists tasks_user_created_idx on public.tasks (user_id, created_at desc);

create table if not exists public.pomodoro_settings (
  user_id uuid primary key references public.users (id) on delete cascade,
  focus_time int not null default 25 check (focus_time > 0 and focus_time <= 180),
  break_time int not null default 5 check (break_time > 0 and break_time <= 60),
  sessions int not null default 4 check (sessions > 0 and sessions <= 20),
  alarm_sound text not null default 'bell',
  updated_at timestamptz not null default now()
);

create table if not exists public.session_history (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.users (id) on delete cascade,
  completed_sessions int not null default 0 check (completed_sessions >= 0),
  date date not null default (timezone('utc', now()))::date,
  unique (user_id, date)
);

create index if not exists session_history_user_date_idx
  on public.session_history (user_id, date desc);

alter table public.users enable row level security;
alter table public.tasks enable row level security;
alter table public.pomodoro_settings enable row level security;
alter table public.session_history enable row level security;

create policy "users_select_own" on public.users
  for select using (auth.uid() = id);
create policy "users_insert_own" on public.users
  for insert with check (auth.uid() = id);
create policy "users_update_own" on public.users
  for update using (auth.uid() = id);

create policy "tasks_select_own" on public.tasks
  for select using (auth.uid() = user_id);
create policy "tasks_insert_own" on public.tasks
  for insert with check (auth.uid() = user_id);
create policy "tasks_update_own" on public.tasks
  for update using (auth.uid() = user_id);
create policy "tasks_delete_own" on public.tasks
  for delete using (auth.uid() = user_id);

create policy "pomodoro_select_own" on public.pomodoro_settings
  for select using (auth.uid() = user_id);
create policy "pomodoro_insert_own" on public.pomodoro_settings
  for insert with check (auth.uid() = user_id);
create policy "pomodoro_update_own" on public.pomodoro_settings
  for update using (auth.uid() = user_id);

create policy "history_select_own" on public.session_history
  for select using (auth.uid() = user_id);
create policy "history_insert_own" on public.session_history
  for insert with check (auth.uid() = user_id);
create policy "history_update_own" on public.session_history
  for update using (auth.uid() = user_id);

alter publication supabase_realtime add table public.tasks;
alter publication supabase_realtime add table public.users;
alter publication supabase_realtime add table public.pomodoro_settings;
alter publication supabase_realtime add table public.session_history;

create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  insert into public.users (id, email, theme, onboarding_completed)
  values (new.id, new.email, 'dark', false)
  on conflict (id) do nothing;

  insert into public.pomodoro_settings (user_id)
  values (new.id)
  on conflict (user_id) do nothing;

  return new;
end;
$$;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
  after insert on auth.users
  for each row execute function public.handle_new_user();
