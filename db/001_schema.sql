-- perch's database: where it keeps what it has seen.
-- Lives in its own schema, which is not exposed through the project's web API.
-- Row level security is on with no policies, so only the owner connection used by perch can touch it.

create schema if not exists perch;
revoke all on schema perch from public, anon, authenticated;

-- windows (sources) perch watches
create table if not exists perch.windows (
  key        text primary key,
  label      text not null,
  kind       text not null,
  updated_at timestamptz not null default now()
);

-- one row per run
create table if not exists perch.runs (
  id         bigint generated always as identity primary key,
  ran_at     timestamptz not null default now(),
  checks     int not null default 0,
  errors     int not null default 0,
  fresh      int not null default 0,
  sent       int not null default 0
);

-- one row per window visited in a run
create table if not exists perch.visits (
  id         bigint generated always as identity primary key,
  run_id     bigint references perch.runs(id) on delete cascade,
  window_key text not null,
  at         timestamptz not null default now(),
  ok         boolean not null,
  items      int,
  error      text
);
create index if not exists visits_window_at on perch.visits (window_key, at desc);
create index if not exists visits_run on perch.visits (run_id);

-- every job perch has spotted
create table if not exists perch.jobs (
  fp            text primary key,          -- same fingerprint as seen.json
  window_key    text not null,
  title         text not null,
  org           text,
  place         text,
  kind          text,
  link          text,
  published_at  timestamptz,
  first_seen_at timestamptz not null default now(),
  last_seen_at  timestamptz not null default now(),
  liked         boolean,                   -- passed the filters
  stars         smallint,
  tags          text[],
  sent_at      timestamptz                -- when it was sent
);
create index if not exists jobs_first_seen on perch.jobs (first_seen_at desc);
create index if not exists jobs_sent on perch.jobs (sent_at desc) where sent_at is not null;

-- what each user did with an alert (button taps)
create table if not exists perch.taps (
  id         bigint generated always as identity primary key,
  fp         text not null references perch.jobs(fp) on delete cascade,
  who        text not null,
  verdict    text not null,
  at         timestamptz not null default now(),
  unique (fp, who)
);

-- small key/value notes (e.g. where it left off reading taps)
create table if not exists perch.notes (
  key   text primary key,
  value jsonb not null,
  at    timestamptz not null default now()
);

alter table perch.windows enable row level security;
alter table perch.runs enable row level security;
alter table perch.visits  enable row level security;
alter table perch.jobs  enable row level security;
alter table perch.taps   enable row level security;
alter table perch.notes   enable row level security;
revoke all on all tables in schema perch from public, anon, authenticated;
