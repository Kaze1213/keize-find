create table if not exists public.content (
 id uuid primary key default gen_random_uuid(),
 type text not null check (type in ('project','report')),
 title text not null check (char_length(title) between 1 and 100),
 category text not null default 'AI',
 summary text not null check (char_length(summary) between 1 and 500),
 image_url text,
 content_url text,
 tags text[] not null default '{}',
 status text not null default 'draft' check (status in ('draft','published')),
 created_at timestamptz not null default now(),
 updated_at timestamptz not null default now()
);
alter table public.content enable row level security;
drop policy if exists "Public can read published content" on public.content;
create policy "Public can read published content" on public.content for select to anon, authenticated using (status = 'published');
drop policy if exists "Admins can manage content" on public.content;
create policy "Admins can manage content" on public.content for all to authenticated
using ((auth.jwt() -> 'app_metadata' ->> 'role') = 'admin')
with check ((auth.jwt() -> 'app_metadata' ->> 'role') = 'admin');
-- Create your user in Supabase Authentication > Users, then set app_metadata to {"role":"admin"}.
-- Never put the service_role secret key in the website.