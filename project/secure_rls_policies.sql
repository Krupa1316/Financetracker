-- Secure access rules for Personal Finance Tracker
--
-- Run this whole file in the Supabase SQL Editor, after create_tables_step_by_step.sql and
-- add_wishlist_table.sql. It is safe to run again. If any step fails, nothing changes.
--
-- It changes access rules, adds three lookup indexes and never touches your data:
--   * Users read and change only their own profile, transactions and wishlist.
--   * Group members read their group, its members and its goals.
--   * Anyone who has a group's ID can join it, so treat the ID like an invitation.
--   * Members add goals and change a goal's priority. Only the goal's creator can
--     edit the rest of it or delete it.
--   * Signed-out visitors get nothing.
--
-- Do not run older policy scripts after this one. Postgres combines policies with OR,
-- so one open policy is enough to undo these rules.

begin;

-- ========================================
-- 1. Stop if a table is missing
-- ========================================
do $$
declare
  missing_tables text;
begin
  select string_agg(table_name, ', ') into missing_tables
  from unnest(array['users', 'transactions', 'groups', 'group_members', 'group_goals', 'wishlist_items']) as table_name
  where to_regclass('public.' || table_name) is null;

  if missing_tables is not null then
    raise exception 'Nothing was changed. Missing table(s): %. Run create_tables_step_by_step.sql and add_wishlist_table.sql first.',
      missing_tables;
  end if;
end;
$$;

-- ========================================
-- 2. Start clean: remove every existing policy, whatever it is called
-- ========================================
do $$
declare
  old_policy record;
begin
  for old_policy in
    select tablename, policyname from pg_policies
    where schemaname = 'public'
      and tablename in ('users', 'transactions', 'groups', 'group_members', 'group_goals', 'wishlist_items')
  loop
    execute format('drop policy %I on public.%I', old_policy.policyname, old_policy.tablename);
  end loop;
end;
$$;

alter table public.users enable row level security;
alter table public.transactions enable row level security;
alter table public.groups enable row level security;
alter table public.group_members enable row level security;
alter table public.group_goals enable row level security;
alter table public.wishlist_items enable row level security;

-- ========================================
-- 3. Table privileges: only what the app uses
-- ========================================
revoke all on public.users, public.transactions, public.groups,
  public.group_members, public.group_goals, public.wishlist_items
  from public, anon, authenticated;

grant select, insert, update on public.users to authenticated;
grant select, insert on public.groups, public.group_members to authenticated;
grant select, insert, update, delete
  on public.transactions, public.group_goals, public.wishlist_items to authenticated;

-- ========================================
-- 4. Group membership lookup
-- ========================================
-- A policy on group_members that reads group_members calls itself forever ("infinite
-- recursion"). This function reads the table as its owner, which skips the policy.
-- The private schema is not part of the Supabase API, so nobody can call it directly.
create schema if not exists private;

create or replace function private.current_user_group_ids()
returns setof uuid
language sql
stable
security definer
set search_path = ''
as $$
  select group_id from public.group_members where user_id = (select auth.uid());
$$;

revoke all on function private.current_user_group_ids() from public;
grant execute on function private.current_user_group_ids() to authenticated;

-- ========================================
-- 5. Personal data: owner only
-- ========================================
create policy "Users read own profile" on public.users
  for select to authenticated
  using (id = (select auth.uid()));

-- The email must be the one the user signed in with. Emails are unique in this table,
-- so without this check a user could block someone else's sign-up.
create policy "Users create own profile" on public.users
  for insert to authenticated
  with check (id = (select auth.uid()) and lower(email) = lower((select auth.jwt()) ->> 'email'));

create policy "Users update own profile" on public.users
  for update to authenticated
  using (id = (select auth.uid()))
  with check (id = (select auth.uid()) and lower(email) = lower((select auth.jwt()) ->> 'email'));

create policy "Users manage own transactions" on public.transactions
  for all to authenticated
  using (user_id = (select auth.uid()))
  with check (user_id = (select auth.uid()));

create policy "Users manage own wishlist items" on public.wishlist_items
  for all to authenticated
  using (user_id = (select auth.uid()))
  with check (user_id = (select auth.uid()));

-- ========================================
-- 6. Groups: members only
-- ========================================
-- The app reads a new group back before its creator is added as a member, so the
-- creator needs their own way in.
create policy "Members and creator read group" on public.groups
  for select to authenticated
  using (created_by = (select auth.uid()) or id in (select private.current_user_group_ids()));

create policy "Users create own groups" on public.groups
  for insert to authenticated
  with check (created_by = (select auth.uid()));

create policy "Members read group memberships" on public.group_members
  for select to authenticated
  using (group_id in (select private.current_user_group_ids()));

-- These columns allow empty values, but the app cannot display them. Without the checks
-- below, one member could break a list for the whole group.
create policy "Users join groups as themselves" on public.group_members
  for insert to authenticated
  with check (user_id = (select auth.uid()) and joined_at is not null);

create policy "Members read goals" on public.group_goals
  for select to authenticated
  using (group_id in (select private.current_user_group_ids()));

create policy "Members add own goals" on public.group_goals
  for insert to authenticated
  with check (
    user_id = (select auth.uid())
    and group_id in (select private.current_user_group_ids())
    and num_nulls(target_amount, current_amount, priority_level, created_at) = 0
  );

create policy "Members update goals" on public.group_goals
  for update to authenticated
  using (group_id in (select private.current_user_group_ids()))
  with check (
    group_id in (select private.current_user_group_ids())
    and num_nulls(target_amount, current_amount, priority_level, created_at) = 0
  );

create policy "Goal creators delete own goals" on public.group_goals
  for delete to authenticated
  using (user_id = (select auth.uid()) and group_id in (select private.current_user_group_ids()));

-- The app sends the whole goal on every update, and a policy cannot compare old and new
-- values. This trigger keeps the fields that the user may not change.
create or replace function private.protect_group_goal_fields()
returns trigger
language plpgsql
set search_path = ''
as $$
declare
  requested_priority public.group_goals.priority_level%type := new.priority_level;
begin
  -- The dashboard and the service role have no signed-in user and are not limited.
  if auth.uid() is null then
    return new;
  end if;

  if auth.uid() is distinct from old.user_id then
    new := old;
    new.priority_level := requested_priority;
    return new;
  end if;

  new.id := old.id;
  new.group_id := old.group_id;
  new.user_id := old.user_id;
  new.created_at := old.created_at;
  return new;
end;
$$;

revoke all on function private.protect_group_goal_fields() from public;

drop trigger if exists protect_group_goal_fields on public.group_goals;
create trigger protect_group_goal_fields
  before update on public.group_goals
  for each row execute function private.protect_group_goal_fields();

-- ========================================
-- 7. Profile creation at sign-up
-- ========================================
-- Runs as its owner, so it needs no open insert policy on users.
create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  insert into public.users (id, name, email, base_color)
  values (
    new.id,
    coalesce(new.raw_user_meta_data ->> 'name', split_part(new.email, '@', 1)),
    new.email,
    (array['#3B82F6', '#10B981', '#F59E0B', '#EF4444', '#8B5CF6',
           '#F97316', '#06B6D4', '#84CC16', '#EC4899', '#6366F1'])[floor(random() * 10 + 1)::int]
  )
  on conflict (id) do nothing;
  return new;
exception
  when others then
    -- Do not block the sign-up: the app creates a missing profile at the next sign-in.
    raise log 'Could not create the profile for user %: %', new.id, sqlerrm;
    return new;
end;
$$;

revoke all on function public.handle_new_user() from public, anon, authenticated;

do $$
begin
  if not exists (
    select 1 from pg_trigger
    where tgrelid = 'auth.users'::regclass and tgname = 'on_auth_user_created'
  ) then
    create trigger on_auth_user_created
      after insert on auth.users
      for each row execute function public.handle_new_user();
  end if;
end;
$$;

-- ========================================
-- 8. Indexes for the columns the policies filter by
-- ========================================
create index if not exists idx_transactions_user_id on public.transactions (user_id);
create index if not exists idx_group_members_user_id on public.group_members (user_id);
create index if not exists idx_group_goals_group_id on public.group_goals (group_id);

commit;

select 'Access rules applied. Run check_rls_policies.sql to see them.' as status;
