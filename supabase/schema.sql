-- ==========================================================================
-- 하리공주 동화책 — Supabase 스키마
-- Supabase 대시보드 → SQL Editor 에 붙여 넣고 한 번 실행하면 된다. (재실행해도 안전)
--
-- · book_settings : 8편 동화의 순서(sort_order)와 공개 여부(is_public)
-- · page_audio    : 동화별 1~12쪽(0-based page_index 0~11) 녹음 메타와 재생 선택(voice_mode)
-- · Storage 버킷  : story-recordings (public) — 웹에서 누구나 재생, 쓰기는 로그인 계정만
-- · RLS           : SELECT 는 anon·authenticated 모두 허용,
--                   INSERT/UPDATE/DELETE 는 authenticated(로그인한 관리자 계정) 전용
-- ==========================================================================

-- ---------- 1. 테이블 ----------
create table if not exists public.book_settings (
  book_id    text primary key,
  sort_order integer not null default 0,
  is_public  boolean not null default true,
  updated_at timestamptz not null default now()
);

create table if not exists public.page_audio (
  book_id      text not null,
  page_index   integer not null check (page_index >= 0 and page_index <= 11),
  storage_path text not null,
  mime         text not null default 'audio/mp4',
  duration_ms  integer,
  voice_mode   text not null default 'recording' check (voice_mode in ('original', 'recording')),
  updated_at   timestamptz not null default now(),
  primary key (book_id, page_index)
);

-- ---------- 2. updated_at 자동 갱신 트리거 ----------
create or replace function public.hari_touch_updated_at()
returns trigger
language plpgsql
as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

drop trigger if exists book_settings_touch on public.book_settings;
create trigger book_settings_touch
  before update on public.book_settings
  for each row execute function public.hari_touch_updated_at();

drop trigger if exists page_audio_touch on public.page_audio;
create trigger page_audio_touch
  before update on public.page_audio
  for each row execute function public.hari_touch_updated_at();

-- ---------- 3. 기본 동화 8편 시드(없을 때만) ----------
insert into public.book_settings (book_id, sort_order, is_public) values
  ('snow',       0, true),
  ('rapunzel',   1, true),
  ('cinderella', 2, true),
  ('sleeping',   3, true),
  ('fart',       4, true),
  ('mermaid',    5, true),
  ('pigs',       6, true),
  ('goat',       7, true)
on conflict (book_id) do nothing;

-- ---------- 4. RLS (행 수준 보안) ----------
alter table public.book_settings enable row level security;
alter table public.page_audio    enable row level security;

-- SELECT: 가족 누구나(로그인 없이 anon 포함)
drop policy if exists "book_settings select for all" on public.book_settings;
create policy "book_settings select for all"
  on public.book_settings for select
  to anon, authenticated
  using (true);

drop policy if exists "page_audio select for all" on public.page_audio;
create policy "page_audio select for all"
  on public.page_audio for select
  to anon, authenticated
  using (true);

-- INSERT / UPDATE / DELETE: 로그인한 계정만
-- (선택) 특정 관리자 이메일만 허용하려면 각 정책의 using / with check 끝에
--   and (auth.jwt() ->> 'email') = any (array['you@example.com', 'family@example.com'])
-- 를 덧붙인다. Supabase Auth → Users 에서 만든 관리자 이메일과 같아야 한다.
drop policy if exists "book_settings insert authenticated" on public.book_settings;
create policy "book_settings insert authenticated"
  on public.book_settings for insert
  to authenticated
  with check (true);

drop policy if exists "book_settings update authenticated" on public.book_settings;
create policy "book_settings update authenticated"
  on public.book_settings for update
  to authenticated
  using (true)
  with check (true);

drop policy if exists "book_settings delete authenticated" on public.book_settings;
create policy "book_settings delete authenticated"
  on public.book_settings for delete
  to authenticated
  using (true);

drop policy if exists "page_audio insert authenticated" on public.page_audio;
create policy "page_audio insert authenticated"
  on public.page_audio for insert
  to authenticated
  with check (true);

drop policy if exists "page_audio update authenticated" on public.page_audio;
create policy "page_audio update authenticated"
  on public.page_audio for update
  to authenticated
  using (true)
  with check (true);

drop policy if exists "page_audio delete authenticated" on public.page_audio;
create policy "page_audio delete authenticated"
  on public.page_audio for delete
  to authenticated
  using (true);

-- ---------- 5. Storage 버킷 story-recordings (public) ----------
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values (
  'story-recordings', 'story-recordings', true, 52428800,
  array['audio/mp4','audio/x-m4a','audio/m4a','audio/webm','audio/mpeg','audio/mp3',
        'audio/ogg','audio/wav','audio/x-wav','audio/aac','audio/flac']
)
on conflict (id) do update
  set public = true,
      file_size_limit = excluded.file_size_limit,
      allowed_mime_types = excluded.allowed_mime_types;

-- Storage 객체 정책 — 읽기는 누구나, 올리기·바꾸기·지우기는 로그인 계정만
drop policy if exists "story-recordings public read" on storage.objects;
create policy "story-recordings public read"
  on storage.objects for select
  to anon, authenticated
  using (bucket_id = 'story-recordings');

drop policy if exists "story-recordings auth insert" on storage.objects;
create policy "story-recordings auth insert"
  on storage.objects for insert
  to authenticated
  with check (bucket_id = 'story-recordings');

drop policy if exists "story-recordings auth update" on storage.objects;
create policy "story-recordings auth update"
  on storage.objects for update
  to authenticated
  using (bucket_id = 'story-recordings')
  with check (bucket_id = 'story-recordings');

drop policy if exists "story-recordings auth delete" on storage.objects;
create policy "story-recordings auth delete"
  on storage.objects for delete
  to authenticated
  using (bucket_id = 'story-recordings');
