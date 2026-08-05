# 개발자 웹 이력서 개발 로드맵

정적 웹 기반의 1페이지 개발자 이력서를 만들기 위한 단계별 계획입니다.

## 기술 스택

| 구분 | 기술 | 비고 |
|---|---|---|
| 마크업 | HTML5 | 시맨틱 태그 기반 |
| 스타일 | Tailwind CSS v4 | 유틸리티 클래스 중심 |
| 커스텀 스타일 | CSS | 애니메이션, 프린트 스타일 등 Tailwind로 처리하기 어려운 부분 |
| 인터랙션 | Vanilla JavaScript | 프레임워크 없이 순수 JS |
| 배포 | GitHub Pages | 정적 호스팅 (Netlify/Vercel도 가능) |

빌드 도구는 Tailwind CLI만 사용합니다. 번들러(Vite, Webpack)는 이 규모에서는 불필요합니다.

---

## 프로젝트 구조

```
claude-code-mastery/
├── index.html          # 이력서 본문 (단일 페이지)
├── src/
│   └── input.css       # Tailwind 지시문 + 커스텀 CSS
├── dist/
│   └── output.css      # 빌드 결과물 (index.html에서 링크)
├── js/
│   ├── theme.js        # 다크모드 토글
│   └── main.js         # 스크롤/네비게이션 등 인터랙션
├── assets/
│   ├── profile.jpg     # 프로필 사진
│   └── resume.pdf      # PDF 이력서 (다운로드용)
├── package.json
└── ROADMAP.md
```

---

## Phase 1. 프로젝트 세팅

**목표:** Tailwind가 적용된 빈 페이지가 브라우저에 뜨는 상태

- [ ] `npm init -y`로 프로젝트 초기화
- [ ] `npm install -D tailwindcss @tailwindcss/cli` 설치
- [ ] `src/input.css`에 `@import "tailwindcss";` 작성
- [ ] `package.json`에 스크립트 추가
  ```json
  "scripts": {
    "dev": "npx @tailwindcss/cli -i ./src/input.css -o ./dist/output.css --watch",
    "build": "npx @tailwindcss/cli -i ./src/input.css -o ./dist/output.css --minify"
  }
  ```
- [ ] `index.html` 기본 골격 작성 (`lang="ko"`, viewport 메타태그, `dist/output.css` 링크)
- [ ] `.gitignore`에 `node_modules/` 추가
- [ ] Tailwind 클래스(`bg-slate-900 text-white` 등)가 실제로 적용되는지 확인

> 빠르게 프로토타이핑만 하려면 CDN(`<script src="https://cdn.tailwindcss.com"></script>`)으로 시작해도 되지만, 실제 배포에는 CLI 빌드를 사용합니다.

---

## Phase 2. 디자인 시스템 정의

**목표:** 색상·타이포·간격 규칙을 먼저 정해서 이후 작업의 일관성 확보

- [ ] 컬러 팔레트 확정 (주색 1개 + 중립색 계열)
- [ ] `src/input.css`에 `@theme`로 커스텀 토큰 정의
  ```css
  @theme {
    --color-brand: #2563eb;
    --font-sans: "Pretendard", system-ui, sans-serif;
  }
  ```
- [ ] 한글 웹폰트 적용 (Pretendard 권장)
- [ ] 반응형 브레이크포인트 기준 정리 (모바일 우선 → `md:` → `lg:`)
- [ ] 섹션 공통 레이아웃 규칙 정의 (최대 너비, 좌우 여백, 섹션 간 상하 간격)

---

## Phase 3. 콘텐츠 구조 설계

**목표:** 실제 텍스트를 채우기 전에 어떤 섹션이 어떤 순서로 들어갈지 확정

- [ ] 섹션 순서 확정
  1. **Header / Hero** — 이름, 직군, 한 줄 소개, 연락처, GitHub/LinkedIn 링크
  2. **About** — 3~4문장 자기소개
  3. **Skills** — 언어 / 프레임워크 / 도구 카테고리별 정리
  4. **Experience** — 회사, 직책, 기간, 주요 성과 3~4개 (불릿)
  5. **Projects** — 프로젝트명, 설명, 사용 기술, 링크(GitHub/데모)
  6. **Education** — 학력, 자격증, 교육 이수
  7. **Footer** — 이메일, 저작권, 맨 위로 가기
- [ ] 각 섹션에 `id` 부여 (`#about`, `#skills`, ...)
- [ ] 시맨틱 태그로 마크업 (`<header>`, `<section>`, `<article>`, `<footer>`)
- [ ] 실제 내용 없이 더미 텍스트로 먼저 골격 완성

---

## Phase 4. 레이아웃 & 스타일 구현

**목표:** 데스크톱/모바일 모두에서 보기 좋은 정적 페이지 완성

- [ ] Hero 섹션 — 프로필 이미지 + 소개 텍스트 (모바일 세로, 데스크톱 가로 배치)
- [ ] 네비게이션 바 — `sticky top-0` + 반투명 배경(`backdrop-blur`)
- [ ] Skills — 태그/뱃지 형태의 `flex flex-wrap` 레이아웃
- [ ] Experience — 타임라인 스타일 (좌측 세로선 + 마커)
- [ ] Projects — 카드 그리드 (`grid grid-cols-1 md:grid-cols-2 gap-6`)
- [ ] 반응형 검증: 375px / 768px / 1280px
- [ ] hover / focus 상태 스타일 추가 (`transition`으로 부드럽게)

---

## Phase 5. JavaScript 인터랙션

**목표:** 정적 페이지에 최소한의 동적 기능 추가

- [ ] **다크모드 토글**
  - `document.documentElement.classList.toggle('dark')`
  - `localStorage`에 선택 저장, 첫 로드 시 복원
  - 미설정 시 `prefers-color-scheme` 따라가기
  - Tailwind v4에서는 `@custom-variant dark (&:where(.dark, .dark *));` 선언 필요
- [ ] **스무스 스크롤** — 네비게이션 앵커 클릭 시 부드럽게 이동
- [ ] **스크롤 스파이** — `IntersectionObserver`로 현재 보는 섹션 메뉴 강조
- [ ] **등장 애니메이션** — 스크롤 진입 시 fade-in / slide-up
- [ ] **모바일 햄버거 메뉴** — 토글 열기/닫기
- [ ] **이메일 복사 버튼** — `navigator.clipboard.writeText()` + 완료 토스트

---

## Phase 6. 접근성 & 최적화

**목표:** 채용 담당자가 어떤 환경에서 열어도 문제없이 보이게

- [ ] 이미지 `alt` 속성, 링크 `aria-label` 작성
- [ ] 키보드 탭 이동 순서 확인, `focus-visible` 스타일 적용
- [ ] 명도 대비 4.5:1 이상 확인 (라이트/다크 모두)
- [ ] 프로필 이미지 WebP 변환 + `loading="lazy"`
- [ ] SEO 메타태그: `<title>`, `description`, Open Graph, 파비콘
- [ ] **프린트 스타일** — `@media print`로 네비/토글 숨기고 A4에 맞게 정리
- [ ] Lighthouse 점수 확인 (목표: 성능·접근성·SEO 90점 이상)

---

## Phase 7. 배포

**목표:** 공유 가능한 URL 확보

- [ ] `npm run build`로 CSS 최소화 빌드
- [ ] Git 저장소 초기화 및 커밋 (`dist/output.css`는 커밋에 포함)
- [ ] GitHub 저장소 생성 후 푸시
- [ ] GitHub Pages 활성화 (Settings → Pages → main 브랜치)
- [ ] 배포된 URL을 실제 모바일 기기에서 확인
- [ ] (선택) 커스텀 도메인 연결

---

## Phase 8. 마무리 & 확장 (선택)

- [ ] 실제 이력서 내용으로 더미 텍스트 전부 교체
- [ ] PDF 버전 다운로드 버튼 추가
- [ ] 한/영 언어 전환 기능
- [ ] 방문자 분석 (Google Analytics 등)
- [ ] 콘텐츠를 `resume.json`으로 분리하고 JS로 렌더링 → 내용 수정이 쉬워짐

---

## 예상 일정

| Phase | 내용 | 소요 |
|---|---|---|
| 1~2 | 세팅 + 디자인 시스템 | 0.5일 |
| 3~4 | 구조 설계 + 레이아웃 | 1.5일 |
| 5 | JS 인터랙션 | 1일 |
| 6~7 | 최적화 + 배포 | 1일 |
| 8 | 확장 기능 | 선택 |

**총 4일 내외** (하루 3~4시간 기준)

---

## 진행 원칙

1. **모바일 우선** — 좁은 화면부터 만들고 넓혀갑니다.
2. **Phase 순서 지키기** — 디자인 토큰 없이 레이아웃부터 짜면 나중에 전부 수정하게 됩니다.
3. **내용은 나중에** — 더미 텍스트로 구조를 먼저 완성하고, 마지막에 실제 내용을 채웁니다.
4. **의존성 최소화** — 라이브러리 추가 전에 Vanilla JS로 가능한지 먼저 확인합니다.
