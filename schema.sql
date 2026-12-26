-- Mini GrowEngines: database schema for Supabase (Postgres).
-- Run this in the Supabase SQL Editor. All sample data is invented.

-- GrowBD: prospects in the sales pipeline
create table leads (
  id           uuid primary key default gen_random_uuid(),
  company      text,
  contact_name text,
  source       text,
  stage        text,
  created_at   timestamptz default now()
);

-- GrowDigital: marketing campaigns (spend is empty for organic campaigns)
create table campaigns (
  id              uuid primary key default gen_random_uuid(),
  name            text,
  channel         text,
  spend           numeric,
  leads_generated int4,
  start_date      date
);

-- GrowCX: existing customers
create table customers (
  id           uuid primary key default gen_random_uuid(),
  company      text,
  plan         text,
  health_score int4,
  renewal_date date
);

-- GrowAI: lead scores (one lead can have many scores over time)
create table scores (
  id        uuid primary key default gen_random_uuid(),
  lead_id   uuid references leads(id),
  score     int4,
  reason    text,
  scored_at timestamptz default now()
);

-- Optional sample data
insert into leads (company, contact_name, source, stage) values
  ('Nile Tech Solutions', 'Omar Hassan', 'LinkedIn', 'new'),
  ('Delta Foods Co', 'Mona Adel', 'Referral', 'qualified');

insert into campaigns (name, channel, spend, leads_generated, start_date) values
  ('Winter Launch', 'LinkedIn', 1250.75, 42, '2026-12-01'),
  ('Newsletter Relaunch', 'Email', null, 9, '2026-11-08');

insert into customers (company, plan, health_score, renewal_date) values
  ('Cairo Retail Group', 'Premium', 85, '2027-03-15'),
  ('Alex Logistics', 'Basic', 62, '2027-01-20');

insert into scores (lead_id, score, reason)
  select id, 78, 'Strong fit and active engagement'
  from leads where company = 'Nile Tech Solutions';

-- Row Level Security is off in this training project.
-- If you turn it on, the API needs read policies, otherwise /summary returns zeros:
--
-- alter table leads enable row level security;
-- create policy "read leads" on leads for select to anon using (true);
-- (repeat for campaigns, customers and scores)
