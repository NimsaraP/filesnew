-- =====================================================
-- JOBLK DATABASE SCHEMA
-- Run this ONCE in your Supabase SQL Editor
-- Supabase Dashboard → SQL Editor → New Query → Paste → Run
-- =====================================================

-- 1. Create jobs table
create table if not exists public.jobs (
  id          bigint generated always as identity primary key,
  title       text not null,
  company     text not null,
  category    text not null default 'Other',
  badge       text default '',
  location    text default '',
  deadline    date,
  description text not null,
  apply_link  text not null,
  image_url   text default '',
  emoji       text default '💼',
  is_active   boolean default true,
  created_at  timestamptz default now()
);

-- 2. Enable Row Level Security
alter table public.jobs enable row level security;

-- 3. Allow ANYONE to READ active jobs (public site)
create policy "Public can read active jobs"
  on public.jobs for select
  using (is_active = true);

-- 4. Allow ANYONE to INSERT jobs
--    (the admin page uses the anon key + password check in the UI)
create policy "Anyone can insert jobs"
  on public.jobs for insert
  with check (true);

-- 5. Allow ANYONE to UPDATE jobs
create policy "Anyone can update jobs"
  on public.jobs for update
  using (true)
  with check (true);

-- 6. Allow ANYONE to DELETE jobs
create policy "Anyone can delete jobs"
  on public.jobs for delete
  using (true);

-- 7. Create storage bucket for job images
insert into storage.buckets (id, name, public)
values ('job-images', 'job-images', true)
on conflict do nothing;

-- 8. Allow public read on images
create policy "Public read job images"
  on storage.objects for select
  using (bucket_id = 'job-images');

-- 9. Allow anyone to upload images
create policy "Anyone can upload job images"
  on storage.objects for insert
  with check (bucket_id = 'job-images');

-- 10. Allow anyone to delete images
create policy "Anyone can delete job images"
  on storage.objects for delete
  using (bucket_id = 'job-images');

-- 11. Seed sample data
insert into public.jobs (title, company, category, badge, location, deadline, description, apply_link, emoji)
values
  ('Software Engineer (Intern)', 'Dialog Axiata PLC', 'IT', 'new', 'Colombo 3', '2026-05-15',
   'Exciting internship for CS undergrads. Work on real-world mobile and backend systems with a senior team.',
   'https://dialog.lk/careers', '💻'),
  ('Management Assistant', 'Ceylon Electricity Board', 'Government', 'gov', 'Colombo 02', '2026-04-30',
   'Government position open island-wide. Degree required. Salary scale MN1-1.',
   'https://ceb.lk/careers', '⚡'),
  ('Financial Analyst', 'Bank of Ceylon', 'Finance', 'hot', 'Colombo 01', '2026-05-20',
   'Analyse financial data and prepare reports. CIMA/ACCA Part qualified preferred. 2+ years experience.',
   'https://boc.lk/careers', '🏦'),
  ('Registered Nurse', 'Nawaloka Hospital', 'Healthcare', 'new', 'Colombo 02', '2026-05-10',
   'SLMC registered nurses required for medical and surgical wards. Competitive salary + benefits.',
   'https://nawaloka.com/careers', '🏥'),
  ('Digital Marketing Executive', 'MAS Holdings', 'Private', '', 'Colombo 05', '2026-05-25',
   'Run social media, SEO, and paid ads. 3+ years experience. Google Ads certified preferred.',
   'https://masholdings.com/careers', '📱'),
  ('Civil Engineer', 'Road Development Authority', 'Government', 'gov', 'Islandwide', '2026-04-28',
   'BSc Civil Engineering from a recognised university. Apply through the government portal.',
   'https://rda.lk/careers', '🏗️');
