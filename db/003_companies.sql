-- Every company perch knows about, whether or not it can watch it yet.
create table if not exists perch.companies (
  name        text primary key,
  status      text not null,          -- watching | blocked | site_gone | not_useful | no_listings
  window_key  text,                   -- set when status = watching
  url         text,
  note        text,
  updated_at  timestamptz not null default now()
);
alter table perch.companies enable row level security;
revoke all on perch.companies from public, anon, authenticated;
grant select on perch.companies to perch_viewer;
drop policy if exists viewer_reads on perch.companies;
create policy viewer_reads on perch.companies for select to perch_viewer using (true);
