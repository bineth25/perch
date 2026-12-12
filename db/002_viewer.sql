-- A read-only role for the dashboard.
-- Its password is set separately and never kept in the repo:
--   alter role perch_viewer with login password '...';
do $$ begin
  if not exists (select 1 from pg_roles where rolname = 'perch_viewer') then
    create role perch_viewer nologin;
  end if;
end $$;

grant usage on schema perch to perch_viewer;
grant select on all tables in schema perch to perch_viewer;
alter default privileges in schema perch grant select on tables to perch_viewer;

-- row level security is on, so the viewer needs its own read-only policies
do $$
declare t text;
begin
  foreach t in array array['windows','runs','visits','jobs','taps','notes'] loop
    execute format('drop policy if exists viewer_reads on perch.%I', t);
    execute format('create policy viewer_reads on perch.%I for select to perch_viewer using (true)', t);
  end loop;
end $$;
