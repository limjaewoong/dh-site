# DH커머스 상담 신청 + 관리자 페이지 설정 가이드

## 파일 구성

| 파일 | 역할 |
|---|---|
| `index.html` | 랜딩 페이지 + 상담 신청 폼 |
| `admin.html` | 관리자 페이지 (로그인 후 신청 목록 확인·상태 변경·메모·CSV 저장) |
| `privacy.html` | 개인정보처리방침 (빈칸 채우기) |
| `config.js` | Supabase 연결 정보 (2개 값만 바꾸면 됨) |
| `setup.sql` | DB 테이블 + 보안 설정 (한 번만 실행) |
| `assets/` | 기존 이미지 폴더 (image37.jpg, image39.jpg) — 직접 넣어 주세요 |

---

## 1단계. Supabase 프로젝트 만들기 (5분)

1. https://supabase.com 가입 → **New project**
2. 프로젝트 이름 입력, DB 비밀번호 설정(따로 보관)
3. **Region은 Northeast Asia (Seoul)** 선택 → 국내 고객이면 속도·개인정보 측면에서 유리
4. 무료(Free) 플랜으로 생성

## 2단계. DB 설정 (2분)

1. 왼쪽 메뉴 **SQL Editor** → New query
2. `setup.sql` 내용을 전부 붙여넣고 **Run**
3. "Success" 확인

> 💡 **이미 예전 setup.sql을 실행했다면** 전체를 다시 실행하지 말고 아래만 실행하세요 (이메일 칸 추가):
>
> ```sql
> alter table public.inquiries add column if not exists email text
>   check (char_length(email) <= 254 and email ~* '^[^@[:space:]]+@[^@[:space:]]+\.[^@[:space:]]+$');
> grant insert (email) on public.inquiries to anon, authenticated;
> ```

## 3단계. 관리자 계정 만들기 (3분)

1. **Authentication → Users → Add user → Create new user**
2. 본인 이메일 + 비밀번호 입력, **Auto Confirm User** 체크 후 생성
3. 다시 **SQL Editor**에서 아래 한 줄 실행 (이메일만 바꾸기)

```sql
insert into public.admins (user_id)
  select id from auth.users where email = 'you@example.com';
```

4. **보안 권장:** Authentication → Sign In / Providers 에서 **Allow new users to sign up** 끄기
   (꺼두지 않아도 관리자 목록에 없는 계정은 데이터를 볼 수 없지만, 꺼두는 게 안전합니다)

## 4단계. config.js 수정 (1분)

**Project Settings → API Keys** (또는 Data API) 에서:

- Project URL → `SUPABASE_URL`
- **Publishable key** (예전 화면이면 `anon` `public` key) → `SUPABASE_KEY`

> ⚠️ `secret` 또는 `service_role` 키는 절대 넣지 마세요. 그 키가 노출되면 보안 설정이 무시됩니다.

## 5단계. 내용 채우기

- `index.html` 푸터: `[운영자명]`, `[000-00-00000]` → 실제 정보로 (사업자번호가 없으면 해당 부분 삭제)
- `privacy.html`: `[운영자명]`, `[이메일 주소]`, 보관 리전 기재
- 전화번호 `010-8503-6864`가 본인 번호인지 확인
- `assets/` 폴더에 이미지 2장 넣기

## 6단계. 배포 (무료)

**가장 쉬운 방법 — Netlify Drop**
1. https://app.netlify.com/drop 접속
2. 파일들이 든 폴더를 통째로 드래그 → 바로 주소가 생김
3. 이후 수정할 때도 폴더를 다시 끌어다 놓으면 됨

(Vercel, GitHub Pages, Cloudflare Pages도 모두 무료로 가능)

## 7단계. 테스트

1. 배포된 주소에서 상담 신청 폼 작성 → "접수되었습니다" 확인
2. `주소/admin.html` 접속 → 관리자 로그인 → 신청 내역 확인
3. 로그아웃 상태에서는 데이터가 보이지 않는지 확인

---

## 알아둘 점

- **무료 플랜 일시정지:** 일정 기간 활동이 없으면 프로젝트가 일시정지될 수 있어요. 그러면 폼 전송이 실패합니다. 관리자 페이지에 주기적으로 들어가 확인하고, 정지되면 대시보드에서 **Restore** 하면 됩니다. (무료 플랜 조건은 바뀔 수 있으니 가입 시 확인)
- **신청 알림:** 지금은 관리자 페이지에서 직접 확인하는 방식입니다. 새 신청 시 이메일·카카오 알림이 필요하면 Supabase Database Webhook 등으로 추가할 수 있어요.
- **보관 기간:** 개인정보처리방침에 "상담 종료 후 1년"으로 적어 두었으니, 기간이 지난 신청은 관리자 페이지에서 삭제해 주세요.
- **백업:** 관리자 페이지의 **CSV 저장** 버튼으로 수시로 내려받아 두면 안전합니다.
- `admin.html` 주소를 외부에 노출하지 않는 게 좋지만, 로그인 + 관리자 등록 없이는 데이터를 볼 수 없도록 DB 단에서 막혀 있습니다.
