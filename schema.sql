-- ─────────────────────────────────────────────────────────────────────────────
-- Campus Maintenance System — Supabase Schema
-- Run this in: https://app.supabase.com → SQL Editor → New Query
-- ─────────────────────────────────────────────────────────────────────────────

-- USERS table
create table if not exists users (
  id          serial primary key,
  name        text        not null,
  email       text        not null unique,
  password    text        not null,   -- bcrypt hash
  role        text        not null default 'student'
                          check (role in ('student', 'staff', 'admin')),
  created_at  timestamptz not null default now()
);

-- REPORTS table
create table if not exists reports (
  id              serial primary key,
  student_number  text        not null,
  category        text        not null
                  check (category in ('Electricity','Water','Cleanliness','Security','Infrastructure','Other')),
  location        text        not null,
  priority        text        not null
                  check (priority in ('Low','Medium','High','Urgent')),
  issue           text        not null,
  status          text        not null default 'Pending'
                  check (status in ('Pending','In Progress','Fixed')),
  notes           text        not null default '',
  report_date     timestamptz not null default now(),
  reported_by     int         references users(id) on delete set null,
  created_at      timestamptz not null default now(),
  updated_at      timestamptz not null default now()
);

-- Auto-update updated_at on reports
create or replace function update_updated_at()
returns trigger language plpgsql as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

drop trigger if exists reports_updated_at on reports;
create trigger reports_updated_at
  before update on reports
  for each row execute function update_updated_at();

-- ─── Seed demo users (passwords are bcrypt of the plain-text shown) ──────────
-- Admin@123   → run "node -e "console.log(require('bcryptjs').hashSync('Admin@123',10))"" to generate your own
-- Staff@123
-- Student@123
-- REPLACE these hash values after running: node backend/seed-hashes.js

insert into users (name, email, password, role) values
  ('Admin User',   'admin@campus.ac.za',   '$2a$10$PLACEHOLDER_ADMIN_HASH',   'admin'),
  ('Staff Member', 'staff@campus.ac.za',   '$2a$10$PLACEHOLDER_STAFF_HASH',   'staff'),
  ('Student One',  'student@campus.ac.za', '$2a$10$PLACEHOLDER_STUDENT_HASH', 'student')
on conflict (email) do nothing;

-- ─── Seed sample reports ─────────────────────────────────────────────────────
insert into reports (student_number, category, location, priority, issue, status, notes, reported_by)
select
  'ST20241001', 'Electricity', 'Block A, Room 204', 'High',
  'Main light fuse blown, no power since morning',
  'In Progress', 'Electrician scheduled for tomorrow',
  (select id from users where email='student@campus.ac.za')
where not exists (select 1 from reports where student_number='ST20241001');

insert into reports (student_number, category, location, priority, issue, status, notes, reported_by)
select
  'ST20241002', 'Water', 'Block B, Bathroom 3', 'Urgent',
  'Burst pipe flooding corridor',
  'Pending', '',
  (select id from users where email='student@campus.ac.za')
where not exists (select 1 from reports where student_number='ST20241002');

insert into reports (student_number, category, location, priority, issue, status, notes, reported_by)
select
  'ST20241003', 'Cleanliness', 'Cafeteria', 'Low',
  'Rubbish overflowing, bins not emptied in 3 days',
  'Fixed', 'Cleaned and new schedule set',
  (select id from users where email='student@campus.ac.za')
where not exists (select 1 from reports where student_number='ST20241003');
