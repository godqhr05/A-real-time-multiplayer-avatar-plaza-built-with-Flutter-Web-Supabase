# 🚀 FriendFinder Plaza (친구찾기 광장)

> ✨ **A real-time multiplayer avatar plaza built with Flutter Web & Supabase**
> (feat. Netlify 서버 폭파와 끊임없는 멀티 버그를 뚫고 일어선 생존기)

**친구찾기 광장**은 친구들과 실시간으로 모여 돌아다니고, 코인을 주고받으며, 가챠를 통해 새로운 아바타를 수집할 수 있는 웹 기반 멀티플레이 공간이야. AI와 페어 프로그래밍하며 맨땅에 헤딩으로 완성한 애증의 결과물이지!

## 🛠 Tech Stack
* **Frontend:** Flutter (Web)
* **Backend:** Supabase (PostgreSQL, Auth, Realtime)
* **Hosting:** Vercel (Netlify 토큰 초과로 인한 긴급 이주...)
* **AI Assistant:** Gemini (코드 디버깅 및 트러블슈팅 전우)

## ✨ Core Features
1. **실시간 멀티플레이:** Supabase Realtime을 이용한 위치 동기화 및 무전 통신
2. **아바타 가챠 시스템:** 일일 퀘스트로 모은 코인으로 아바타 도감 채우기
3. **상호작용:** 친구 터치 시 프로필 조회 및 코인 선물하기 기능
4. **상태 관리 & 퀘스트:** 실시간 DB 구독(Stream)을 통한 즉각적인 UI/재화 업데이트

---

## 💥 Troubleshooting (에러 사냥 일지)
**가감 없이 적는 생생한 삽질의 기록! 수많은 억까를 AI와 함께 밤새워가며 때려잡은 결과물이야.**

### 🩸 Episode 1: 플러터 웹 '하얀 화면'과 이모티콘의 난
* **이슈:** 배포 후 화면이 하얗게 뜨면서 `Uncaught SyntaxError` 발생.
* **해결:** SPA 라우팅 문제로 인한 경로 오류였음. AI 파트너의 조언을 받아 `_redirects` 설정과 `base href` 수정을 통해 1차 해결!
* **폰트 에러:** `Could not find a set of Noto fonts...` 에러로 화면이 멈췄지만, **이모티콘을 텍스트로 치환하지 않고도** 폰트 렌더링 문제를 해결하여 광장의 귀여운 비주얼을 지켜냄!

### 💣 Episode 2: Netlify 서버 폭파 사건
* **이슈:** 잘 돌아가던 광장이 갑자기 셔터를 내림.
* **원인:** **Supabase는 아주 멀쩡하고 아무 문제가 없었으나**, Netlify 측의 전송량(토큰)을 단 하루 만에 다 써버려서 프론트엔드 서버가 잠겨버림.
* **해결:** 미련 없이 Netlify를 버리고 **Vercel**로 호스팅 서버를 전면 이주(Migration)하여 광장을 재오픈함!

### 🛠 Episode 3: 끝없이 반복되는 멀티플레이의 배신
* **이슈:** 개발 과정 내내 멀티 기능이 원인 모르게 계속 깨지고 캐릭터들이 사라짐.
* **원인:** 잦은 코드 수정 과정에서 로직이 누락되거나, 통신 데이터 형식이 맞지 않아 화면이 프리즈되는 현상이 반복적으로 발생함.
* **해결:** AI와 함께 끈질긴 'Print 디버깅'과 로직 전수 조사를 진행, 누락된 리스트 항목을 찾아내고 데이터 필터링을 강화하여 드디어 안정적인 멀티플레이 환경을 구축함!

### 💻 Episode 4: "가현컴"의 반란 (Vercel 배포)
* **이슈:** Vercel CLI로 배포하려는데 `is not a legal HTTP header value` 에러 발생.
* **원인:** 컴퓨터 이름이 한글(**가현컴**)이라 통신 규격(ASCII) 위반으로 튕김.
* **해결:** 윈도우 설정에서 PC 이름을 영문(`Gahyeon-com`)으로 직접 바꾸고 재부팅하는 정공법으로 완벽하게 해결!

---
🔒 Privacy Note: Public 저장소 공개를 위해 기존에 사용했던 실제 인물(지인) 사진 데이터는 모두 저작권 및 초상권 문제가 없는 임시 아바타 이미지로 교체하여 안전하게 업로드했습니다.

---
*Developed by **Gahyeon** (AI Computer Engineering / Professional Error Hunter with AI 🤖)*
