-- What each user actually applied for, with a short summary of the ad kept for later.
create table if not exists perch.applications (
  id            bigint generated always as identity primary key,
  fp            text not null references perch.jobs(fp) on delete cascade,
  who           text not null,
  title         text not null,
  org           text,
  link          text,
  applied_at    timestamptz not null default now(),
  status        text not null default 'applied',
  summary_company text,
  summary_role    text,
  skills          text[],
  closing         text,
  raw_text        text,
  summary_state   text not null default 'pending',   -- pending | done | failed
  attempts        int not null default 0,
  updated_at      timestamptz not null default now(),
  unique (fp, who)
);
create index if not exists applications_who on perch.applications (who, applied_at desc);

-- what Gemini thought of each job it was asked about (one answer per job)
create table if not exists perch.opinions (
  fp        text primary key references perch.jobs(fp) on delete cascade,
  fit       text not null,          -- strong | maybe | no
  stars     smallint,
  reason    text,
  at        timestamptz not null default now()
);

alter table perch.applications enable row level security;
alter table perch.opinions enable row level security;
revoke all on perch.applications, perch.opinions from public, anon, authenticated;
grant select on perch.applications, perch.opinions to perch_viewer;
drop policy if exists viewer_reads on perch.applications;
create policy viewer_reads on perch.applications for select to perch_viewer using (true);
drop policy if exists viewer_reads on perch.opinions;
create policy viewer_reads on perch.opinions for select to perch_viewer using (true);

-- every Applied tap so far becomes an application
insert into perch.applications (fp, who, title, org, link, applied_at)
select p.fp, p.who, c.title, c.org, c.link, p.at
from perch.taps p join perch.jobs c using (fp)
where p.verdict = 'done' and c.window_key <> 'practice'
on conflict (fp, who) do nothing;
