-- Gives the app its own schema and a role that can touch nothing else. Run it once on your PostgreSQL as an owner
-- (on Supabase, as the postgres role). Then set the role's password, a long random value that goes only into your
-- host's DATABASE_URL setting, never into git.
create schema if not exists family_app;
do $$ begin
  if not exists (select 1 from pg_roles where rolname = 'family_app') then
    create role family_app login password '<PASSWORD>' nosuperuser nocreatedb nocreaterole noinherit;
  end if;
end $$;
grant family_app to postgres; -- on a server where your admin role is not called postgres, grant it to that role
alter schema family_app owner to family_app;
alter role family_app set search_path = family_app;
revoke all on schema public from family_app;
revoke create on schema public from family_app;
grant usage on schema family_app to family_app;
-- Belt and braces: the app's tables are private; no API role may read them through PostgREST.
revoke all on schema family_app from anon, authenticated;
alter default privileges in schema family_app revoke all on tables from anon, authenticated;
-- Last step: give the role a login and a long random password (placed only in DATABASE_URL):
--   alter role family_app login password '<PASSWORD>';
