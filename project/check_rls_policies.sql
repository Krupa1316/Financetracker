-- Shows which access rules are active right now. Read-only: it changes nothing.
-- Paste it into the Supabase SQL Editor and look at the "warning" column.
-- "OFF" and "Open" are real holes. The privileges warning is the Supabase default and
-- matters only next to one of those two. The warnings catch the common mistakes, not
-- every possible one, so read the policies too.
-- It is one query because the editor shows only the last result.

select '1. row security' as section,
       c.relname::text as table_name,
       case when c.relrowsecurity then 'on' else 'OFF' end as item,
       '' as details,
       case when not c.relrowsecurity then 'Table privileges alone decide who gets in' else '' end as warning
from pg_class c
where c.relnamespace = 'public'::regnamespace and c.relkind in ('r', 'p')

union all

select '2. policy',
       tablename::text,
       policyname::text,
       format('%s for %s | using: %s | check: %s',
              cmd, array_to_string(roles, ', '), coalesce(qual, '-'), coalesce(with_check, '-')),
       case when 'true' in (qual, with_check) and roles <> '{service_role}' then 'Open: applies to every row' else '' end
from pg_policies
where schemaname = 'public'

union all

select '3. privileges',
       table_name::text,
       grantee::text,
       string_agg(privilege_type, ', ' order by privilege_type),
       case when grantee in ('anon', 'PUBLIC') then 'Signed-out visitors hold privileges: a risk if row security is OFF or a policy is Open' else '' end
from information_schema.role_table_grants
where table_schema = 'public' and grantee in ('anon', 'authenticated', 'PUBLIC')
group by table_name, grantee

order by section, table_name, item;
