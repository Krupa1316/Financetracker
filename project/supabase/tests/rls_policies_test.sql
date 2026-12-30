-- Access rule tests for secure_rls_policies.sql (pgTAP).
-- Run them only against a LOCAL Supabase database that has the tables and the rules applied.
-- Everything happens in one transaction that is rolled back at the end.

begin;
create extension if not exists pgtap with schema extensions;
select plan(50);

-- Test people: alice owns a group, bob joins it, eve stays outside.
create function pg_temp.sign_in(person text) returns void language sql as $$
  select set_config('request.jwt.claims', json_build_object(
    'sub', case person
      when 'alice' then 'a0000000-0000-4000-8000-000000000001'
      when 'bob' then 'b0000000-0000-4000-8000-000000000002'
      when 'eve' then 'e0000000-0000-4000-8000-000000000003' end,
    'email', person || '@example.test',
    'role', 'authenticated')::text, true);
$$;

insert into auth.users (id, email, raw_user_meta_data) values
  ('a0000000-0000-4000-8000-000000000001', 'alice@example.test', '{"name": "Alice"}'),
  ('b0000000-0000-4000-8000-000000000002', 'bob@example.test', '{}'),
  ('e0000000-0000-4000-8000-000000000003', 'eve@example.test', '{}');

-- ---------------------------------------------------------------- structure
select is(
  (select count(*)::int from pg_class
   where relnamespace = 'public'::regnamespace and relrowsecurity
     and relname in ('users', 'transactions', 'groups', 'group_members', 'group_goals', 'wishlist_items')),
  6, 'row level security is on for all six tables');
select is_empty(
  $$select policyname from pg_policies where schemaname = 'public' and 'true' in (qual, with_check)$$,
  'no policy applies to every row');
select is_empty(
  $$select table_name, privilege_type from information_schema.role_table_grants
    where table_schema = 'public' and grantee in ('anon', 'PUBLIC')
      and table_name in ('users', 'transactions', 'groups', 'group_members', 'group_goals', 'wishlist_items')$$,
  'signed-out visitors hold no table privileges');
select is_empty(
  $$select table_name from information_schema.role_table_grants
    where table_schema = 'public' and grantee = 'authenticated'
      and privilege_type in ('TRUNCATE', 'TRIGGER', 'REFERENCES')
      and table_name in ('users', 'transactions', 'groups', 'group_members', 'group_goals', 'wishlist_items')$$,
  'signed-in users hold no table-wide privileges that skip row security');
select results_eq(
  $$select name from public.users where email like '%@example.test' order by email$$,
  array['Alice', 'bob', 'eve'], 'sign-up creates a profile, named after the email when no name is given');

-- -------------------------------------------------- alice sets up her group
set local role authenticated;
select pg_temp.sign_in('alice');

select results_eq(
  $$insert into public.groups (id, name, created_by) values
    ('90000000-0000-4000-8000-000000000009', 'Flat', 'a0000000-0000-4000-8000-000000000001') returning name$$,
  array['Flat'], 'creating a group returns it before the creator is a member');
select lives_ok(
  $$insert into public.group_members (group_id, user_id) values
    ('90000000-0000-4000-8000-000000000009', 'a0000000-0000-4000-8000-000000000001')$$,
  'the creator joins the group');
select results_eq(
  $$insert into public.group_goals (id, group_id, user_id, title, target_amount) values
    ('60000000-0000-4000-8000-000000000006', '90000000-0000-4000-8000-000000000009',
     'a0000000-0000-4000-8000-000000000001', 'Sofa', 500) returning title$$,
  array['Sofa'], 'a member adds a goal');
select lives_ok(
  $$insert into public.transactions (user_id, amount, type, category) values
    ('a0000000-0000-4000-8000-000000000001', 10, 'expense', 'Food')$$, 'a user adds a transaction');
select lives_ok(
  $$insert into public.wishlist_items (user_id, title, estimated_price, category) values
    ('a0000000-0000-4000-8000-000000000001', 'Lamp', 20, 'Home')$$, 'a user adds a wishlist item');
select lives_ok(
  $$insert into public.users (id, name, email, base_color) values
    ('a0000000-0000-4000-8000-000000000001', 'Alice B', 'Alice@Example.test', '#10B981')
    on conflict (id) do update set id = excluded.id, name = excluded.name,
      email = excluded.email, base_color = excluded.base_color$$,
  'the sign-up upsert works on an existing profile, whatever the email case');

select lives_ok(
  $$update public.users set base_color = '#EF4444'$$, 'changing a colour touches only the user''s own profile');
select throws_ok(
  $$insert into public.users (id, name, email) values (gen_random_uuid(), 'Fake', 'alice@example.test')$$,
  '42501', null, 'a user cannot create a profile under another ID');
select throws_ok(
  $$insert into public.users (id, name, email) values
    ('a0000000-0000-4000-8000-000000000001', 'Fake', 'victim@example.test')$$,
  '42501', null, 'a user cannot create a profile with another email address');
select throws_ok(
  $$update public.users set email = 'victim@example.test' where id = 'a0000000-0000-4000-8000-000000000001'$$,
  '42501', null, 'a user cannot claim another email address');
select throws_ok(
  $$insert into public.groups (name, created_by) values ('Fake', 'b0000000-0000-4000-8000-000000000002')$$,
  '42501', null, 'a user cannot create a group in another name');
select throws_ok(
  $$insert into public.group_members (group_id, user_id) values
    ('90000000-0000-4000-8000-000000000009', 'b0000000-0000-4000-8000-000000000002')$$,
  '42501', null, 'a user cannot add someone else to a group');
select throws_ok($$truncate public.transactions$$, '42501', null, 'a signed-in user cannot empty a table');
select throws_ok($$delete from public.groups$$, '42501', null, 'a signed-in user cannot delete groups');
select throws_ok(
  $$update public.group_members set user_id = user_id$$, '42501', null, 'memberships cannot be edited');
select throws_ok(
  $$select private.current_user_group_ids()$$, '42501', null, 'the helper function cannot be called directly');

-- ------------------------------------------------ bob, before and after joining
select pg_temp.sign_in('bob');
select is_empty('select id from public.groups', 'a non-member sees no groups');
select is_empty('select id from public.group_members', 'a non-member sees no memberships');
select is_empty('select id from public.group_goals', 'a non-member sees no goals');

select throws_ok(
  $$insert into public.group_members (group_id, user_id, joined_at) values
    ('90000000-0000-4000-8000-000000000009', 'b0000000-0000-4000-8000-000000000002', null)$$,
  '42501', null, 'a user cannot join without a join date');
select lives_ok(
  $$insert into public.group_members (group_id, user_id) values
    ('90000000-0000-4000-8000-000000000009', 'b0000000-0000-4000-8000-000000000002')$$,
  'a user who has the group ID can join');
select results_eq('select name from public.groups', array['Flat'], 'a member sees the group');
select is((select count(*)::int from public.group_members), 2, 'a member sees the other members');
select results_eq('select title from public.group_goals', array['Sofa'], 'a member sees the goals');
select results_eq('select name from public.users', array['bob'], 'a member still sees only their own profile');

update public.group_goals set priority_level = 3, title = 'Hacked', target_amount = 1, current_amount = 1,
  user_id = 'b0000000-0000-4000-8000-000000000002';
select results_eq(
  $$select title, target_amount::int, current_amount::int, priority_level, user_id from public.group_goals$$,
  $$values ('Sofa', 500, 0, 3, 'a0000000-0000-4000-8000-000000000001'::uuid)$$,
  'a member can change only the priority of another member''s goal');
select throws_ok(
  $$update public.group_goals set priority_level = null$$, '42501', null, 'a member cannot blank a priority');
select throws_ok(
  $$insert into public.group_goals (group_id, user_id, title, target_amount) values
    ('90000000-0000-4000-8000-000000000009', 'b0000000-0000-4000-8000-000000000002', 'Blank', null)$$,
  '42501', null, 'a member cannot add a goal without an amount');
delete from public.group_goals;
select is((select count(*)::int from public.group_goals), 1, 'a member cannot delete another member''s goal');
select throws_ok(
  $$insert into public.group_goals (group_id, user_id, title) values
    ('90000000-0000-4000-8000-000000000009', 'a0000000-0000-4000-8000-000000000001', 'Forged')$$,
  '42501', null, 'a member cannot add a goal in another name');

-- ------------------------------------------------------------ eve, an outsider
select pg_temp.sign_in('eve');
select is_empty('select id from public.groups', 'an outsider sees no groups');
select is_empty('select id from public.group_members', 'an outsider sees no memberships');
select is_empty('select id from public.group_goals', 'an outsider sees no goals');
select is_empty('select id from public.transactions', 'an outsider sees no transactions');
select is_empty('select id from public.wishlist_items', 'an outsider sees no wishlist items');
select throws_ok(
  $$insert into public.group_goals (group_id, user_id, title) values
    ('90000000-0000-4000-8000-000000000009', 'e0000000-0000-4000-8000-000000000003', 'Spam')$$,
  '42501', null, 'an outsider cannot add a goal');
select throws_ok(
  $$insert into public.transactions (user_id, amount, type, category) values
    ('a0000000-0000-4000-8000-000000000001', 1, 'income', 'Fake')$$,
  '42501', null, 'a user cannot add a transaction to another account');
update public.group_goals set title = 'Hacked', priority_level = 1;
delete from public.group_goals;
update public.transactions set amount = 0;
delete from public.transactions;
delete from public.wishlist_items;

-- --------------------------------------------------- alice's data is untouched
select pg_temp.sign_in('alice');
select results_eq(
  'select title, priority_level from public.group_goals', $$values ('Sofa', 3)$$, 'the outsider changed no goals');
select results_eq('select amount::int from public.transactions', array[10], 'the outsider changed no transactions');
select results_eq('select title from public.wishlist_items', array['Lamp'], 'the outsider changed no wishlist items');

update public.group_goals set title = 'Big sofa', current_amount = 50, user_id = 'e0000000-0000-4000-8000-000000000003';
select results_eq(
  $$select title, current_amount::int, user_id from public.group_goals$$,
  $$values ('Big sofa', 50, 'a0000000-0000-4000-8000-000000000001'::uuid)$$,
  'the goal creator can edit the goal but not hand it to someone else');
delete from public.group_goals;
select is_empty('select id from public.group_goals', 'the goal creator can delete the goal');

-- ------------------------------------------------------------ signed-out visitor
set local role anon;
select set_config('request.jwt.claims', '{"role": "anon"}', true);
select throws_ok('select * from public.groups', '42501', null, 'a signed-out visitor cannot read groups');
select throws_ok('select * from public.users', '42501', null, 'a signed-out visitor cannot read profiles');
select throws_ok(
  $$insert into public.users (id, name, email) values (gen_random_uuid(), 'Fake', 'fake@example.test')$$,
  '42501', null, 'a signed-out visitor cannot create profiles');

reset role;
select * from finish();
rollback;
