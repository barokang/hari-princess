/* ==========================================================================
   하리공주 동화책 — 가족 공유 클라우드 설정 (GitHub Pages 전용)
   --------------------------------------------------------------------------
   · url 과 anonKey 를 비워 두면 자동으로 "이 기기에만 저장" 모드로 동작한다.
   · Supabase 프로젝트를 만든 뒤(Supabase/README.md 참고) 아래 세 값을 채우고
     커밋·푸시하면 가족 모두가 같은 순서·공개 설정과 녹음을 함께 본다.
   · anonKey 는 공개되어도 되는 "anon public" 키다. (service_role 키는 절대 넣지 말 것)
   ========================================================================== */
window.HARI_SUPABASE_CONFIG = {
  url: '',                 // 예: 'https://abcdefghijklmnop.supabase.co'
  anonKey: '',             // Supabase → Project Settings → API → anon public
  adminEmails: [],         // 선택: 관리자 이메일 메모용 (실제 차단은 DB RLS가 한다)
  bucket: 'story-recordings'
};
