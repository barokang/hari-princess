# 하리공주 동화책 — 가족 공유 클라우드(Supabase) 연결 3단계

지금은 `supabase-config.js` 가 비어 있어 **이 기기에만 저장**된다. 아래 3단계로 가족 여러 기기가
같은 순서·공개 설정과 녹음을 함께 쓰도록 바꿀 수 있다. (무료 플랜 기준, 결제 정보는 필요 없다)

## 1. 프로젝트 만들기
1. <https://supabase.com> 에 로그인 → **New project**
2. 이름 `hari-princess`, 리전은 가까운 **Northeast Asia (Tokyo)** 정도, 데이터베이스 비밀번호는 따로 보관.
3. 프로젝트가 준비될 때까지 1~2분 기다린다.

## 2. 표·버킷·보안 정책 만들기 + 관리자 계정
1. 왼쪽 **SQL Editor** → `supabase/schema.sql` 내용을 통째로 붙여 넣고 **Run**.
   - `book_settings`·`page_audio` 표, `updated_at` 트리거, 기본 8편,
     RLS 정책(읽기는 누구나 / 쓰기는 로그인 계정만), `story-recordings` 버킷이 한 번에 만들어진다.
2. 왼쪽 **Authentication → Users → Add user → Create new user**
   - 관리자로 쓸 이메일과 비밀번호를 넣고 **Auto Confirm User** 를 켠다(메일 인증 생략).
   - 필요하면 가족 관리자 계정을 여러 개 만들면 된다.

## 3. 설정값 넣고 배포 + (선택) 깨어 있게 하기
1. **Project Settings → API** 에서 **Project URL** 과 **anon public** 키를 복사해
   저장소 루트의 `supabase-config.js` 에 넣는다.

   ```js
   window.HARI_SUPABASE_CONFIG = {
     url: 'https://xxxxxxxx.supabase.co',
     anonKey: 'eyJhbGciOi...',
     adminEmails: ['관리자 이메일'],
     bucket: 'story-recordings'
   };
   ```

   (`service_role` 키는 절대 넣지 않는다. anon 키는 공개되어도 되는 키다.)
2. 커밋·푸시하면 GitHub Pages 에 반영된다. 사이트를 새로 열면 관리자 패널에
   **이메일 로그인** 폼이 뜨고, 로그인 후 순서·공개 변경과 녹음 업로드가 클라우드에 저장된다.

### (선택) 무료 플랜 잠들기 방지
Supabase 무료 프로젝트는 7일쯤 접속이 없으면 일시정지된다.
GitHub 저장소 **Settings → Secrets and variables → Actions** 에
`SUPABASE_URL`, `SUPABASE_ANON_KEY` 두 개의 Repository secret 을 추가하면
`.github/workflows/supabase-keepalive.yml` 이 수요일·일요일(UTC 03:00)에 가볍게 핑을 보낸다.
Secret 을 넣지 않으면 워크플로는 조용히 건너뛴다(실패 알림 없음).

> 워크플로 파일 내용은 `supabase/supabase-keepalive.yml` 에도 같은 것으로 들어 있다.
> GitHub App 권한(Workflows)이 없어 `.github/workflows/` 에 바로 올리지 못한 경우,
> GitHub 웹에서 **Add file → Create new file** → 이름 `.github/workflows/supabase-keepalive.yml` 으로
> 이 내용을 붙여 넣어 저장하면 된다.
