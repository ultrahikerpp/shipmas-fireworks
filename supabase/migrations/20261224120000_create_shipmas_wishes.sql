create table if not exists public.shipmas_wishes (
  id uuid primary key default gen_random_uuid(),
  wish text not null check (char_length(btrim(wish)) between 1 and 20),
  color text not null check (color in ('gold', 'pink', 'blue', 'green', 'rainbow')),
  created_at timestamptz not null default now()
);

alter table public.shipmas_wishes enable row level security;

drop policy if exists "Public can read shipmas wishes" on public.shipmas_wishes;
create policy "Public can read shipmas wishes"
on public.shipmas_wishes for select to anon
using (true);

drop policy if exists "Public can add shipmas wishes" on public.shipmas_wishes;
create policy "Public can add shipmas wishes"
on public.shipmas_wishes for insert to anon
with check (char_length(btrim(wish)) between 1 and 20);

create index if not exists shipmas_wishes_created_at_idx
on public.shipmas_wishes (created_at, id);

do $$
begin
  if not exists (
    select 1 from pg_publication_tables
    where pubname = 'supabase_realtime'
      and schemaname = 'public'
      and tablename = 'shipmas_wishes'
  ) then
    alter publication supabase_realtime add table public.shipmas_wishes;
  end if;
end $$;
