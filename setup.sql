-- الصق هذا كله في Supabase > SQL Editor ثم اضغط Run

create table photos (
  id bigint generated always as identity primary key,
  name text not null,
  path text not null,
  user_id uuid default auth.uid() references auth.users(id),
  created_at timestamptz default now()
);

alter table photos enable row level security;

-- أي أحد يشوف
create policy "everyone can view" on photos
  for select using (true);

-- بس المسجلين يضيفون (وما فيه حذف ولا تعديل عشان تبقى للأبد)
create policy "signed in can add" on photos
  for insert to authenticated
  with check (user_id = auth.uid());

-- مخزن الصور (عام للقراءة)
insert into storage.buckets (id, name, public)
values ('photos', 'photos', true);

create policy "signed in can upload" on storage.objects
  for insert to authenticated
  with check (bucket_id = 'photos');
