-- Following a job after it was tapped: how it went, and gentle reminders.
alter table perch.applications add column if not exists status_at timestamptz;
alter table perch.applications add column if not exists nudged_at timestamptz;   -- last time the user was asked how it went
alter table perch.jobs add column if not exists closes_on date;                 -- when the window says it closes
create index if not exists jobs_closes_on on perch.jobs (closes_on) where closes_on is not null;
create index if not exists jobs_sent_at on perch.jobs (sent_at) where sent_at is not null;
