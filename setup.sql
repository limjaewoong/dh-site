-- ============================================================
-- DH커머스 상담 신청 DB 설정
-- Supabase 대시보드 > SQL Editor 에 전체를 붙여넣고 Run 하세요.
-- ============================================================

-- 1) 상담 신청 테이블
create table if not exists public.inquiries (
  id             uuid primary key default gen_random_uuid(),
  created_at     timestamptz not null default now(),
  name           text not null check (char_length(name) between 1 and 50),
  phone          text not null check (phone ~ '^0[0-9]{8,10}$'),
  email          text check (char_length(email) <= 254 and email ~* '^[^@[:space:]]+@[^@[:space:]]+\.[^@[:space:]]+$'),
  company        text check (char_length(company) <= 100),
  service        text check (char_length(service) <= 100),
  budget         text check (char_length(budget) <= 50),
  message        text check (char_length(message) <= 2000),
  privacy_agreed boolean not null check (privacy_agreed = true),
  status         text not null default '신규'
                 check (status in ('신규', '상담중', '완료', '보류')),
  memo           text check (char_length(memo) <= 2000)
);

create index if not exists inquiries_created_at_idx
  on public.inquiries (created_at desc);

-- 2) 관리자 목록 테이블 (여기 등록된 계정만 신청 내역을 볼 수 있음)
create table if not exists public.admins (
  user_id uuid primary key references auth.users (id) on delete cascade
);

-- 3) 보안 규칙(RLS) 켜기
alter table public.inquiries enable row level security;
alter table public.admins    enable row level security;

-- 4) 권한: 방문자는 "신청 저장"만, 조회·수정은 불가
revoke all on public.inquiries from anon, authenticated;
revoke all on public.admins    from anon, authenticated;

grant insert (name, phone, email, company, service, budget, message, privacy_agreed)
  on public.inquiries to anon, authenticated;
grant select, update (status, memo), delete
  on public.inquiries to authenticated;

-- 5) 관리자 여부 확인 함수
create or replace function public.is_admin()
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1 from public.admins where user_id = (select auth.uid())
  );
$$;

revoke all on function public.is_admin() from public, anon;
grant execute on function public.is_admin() to authenticated;

-- 6) 정책
drop policy if exists "누구나 상담 신청 가능" on public.inquiries;
create policy "누구나 상담 신청 가능"
  on public.inquiries for insert
  to anon, authenticated
  with check (privacy_agreed = true);

drop policy if exists "관리자만 조회" on public.inquiries;
create policy "관리자만 조회"
  on public.inquiries for select
  to authenticated
  using ((select public.is_admin()));

drop policy if exists "관리자만 수정" on public.inquiries;
create policy "관리자만 수정"
  on public.inquiries for update
  to authenticated
  using ((select public.is_admin()))
  with check ((select public.is_admin()));

drop policy if exists "관리자만 삭제" on public.inquiries;
create policy "관리자만 삭제"
  on public.inquiries for delete
  to authenticated
  using ((select public.is_admin()));

-- ============================================================
-- 7) 관리자 등록 (관리자 계정을 만든 "후에" 따로 실행)
--    Authentication > Users > Add user 로 계정을 만든 뒤,
--    아래 이메일을 본인 것으로 바꿔서 이 한 줄만 실행하세요.
-- ============================================================
-- insert into public.admins (user_id)
--   select id from auth.users where email = 'you@example.com';
