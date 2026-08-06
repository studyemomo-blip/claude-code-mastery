# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## 언어 및 커뮤니케이션 규칙

- **기본 응답 언어**: 한국어
- **코드 주석**: 한국어로 작성
- **커밋 메시지**: 한국어로 작성
- **문서화**: 한국어로 작성
- **변수명/함수명**: 영어 (코드 표준 준수)

## 프로젝트 개요

개발자 웹 이력서. 빌드 툴체인 없이 Tailwind CLI만 사용하는 정적 단일 페이지 사이트입니다.

**현재 상태: Phase 1 미완료.** Git으로 추적되는 파일은 `CLAUDE.md`·`ROADMAP.md`·빈 `index.html` 세 개뿐이고(`main` 브랜치, 커밋 `c758d94` 하나), `package.json`·`src/`·`dist/`·`js/`·`assets/`는 아직 생성되지 않았습니다. 아래 명령어와 구조는 `ROADMAP.md`에서 확정한 **계획**이며, Phase 1을 수행하면서 실제로 만들어야 합니다.

`ROADMAP.md`가 이 프로젝트의 단일 기준 문서입니다. 작업 범위를 정하거나 다음 할 일을 판단할 때 먼저 읽으세요.

## 명령어 (Phase 1에서 생성 예정)

```bash
npm run dev      # Tailwind watch 모드 — 개발 중 상시 실행
npm run build    # 배포용 CSS 최소화 빌드
```

실제 정의:

```json
"scripts": {
  "dev": "npx @tailwindcss/cli -i ./src/input.css -o ./dist/output.css --watch",
  "build": "npx @tailwindcss/cli -i ./src/input.css -o ./dist/output.css --minify"
}
```

- 테스트 프레임워크, 린터, 번들러 없음. 검증은 브라우저 확인과 Lighthouse로 합니다.
- `index.html`은 로컬 파일로 바로 열어도 되지만, `fetch`나 모듈 스크립트를 쓴다면 `npx serve` 등으로 서빙해야 합니다.

## 아키텍처

```
index.html      # 전체 이력서 본문. 모든 섹션이 여기 한 파일에 있음
src/input.css   # Tailwind 진입점 + @theme 디자인 토큰 + 커스텀 CSS
dist/output.css # 빌드 산출물 — 직접 수정 금지. index.html이 이 파일을 링크
js/             # theme.js(다크모드), main.js(스크롤/네비게이션)
assets/         # 프로필 이미지, PDF 이력서
```

핵심 제약과 그 이유:

- **`dist/output.css`는 생성 파일이지만 Git에 커밋합니다.** GitHub Pages는 빌드 단계를 실행하지 않으므로 산출물이 저장소에 있어야 배포됩니다.
- **스타일 변경은 `src/input.css`와 HTML 클래스에서만.** `dist/output.css`를 고치면 다음 빌드에 사라집니다.
- **HTML은 단일 파일 유지.** 섹션 분리를 위해 빌드 파이프라인이나 템플릿 엔진을 도입하지 않습니다.
- **의존성 최소화.** 라이브러리 추가 전에 Vanilla JS로 가능한지 먼저 확인합니다. 현재 런타임 의존성은 0개이며 Tailwind만 devDependency입니다.

### Tailwind v4 기준

v3가 아닌 **v4** 문법을 씁니다. `tailwind.config.js`는 사용하지 않습니다.

- 진입점: `@import "tailwindcss";`
- 디자인 토큰: JS 설정 파일이 아니라 CSS의 `@theme { ... }` 블록에 정의
- 다크모드: 클래스 방식을 쓰려면 `@custom-variant dark (&:where(.dark, .dark *));` 선언 필요

### 스타일 배치 기준

Tailwind 유틸리티 클래스를 기본으로 하되, 다음은 `src/input.css`에 커스텀 CSS로 작성합니다:

- keyframe 애니메이션
- `@media print` 프린트 스타일 (네비게이션·다크모드 토글 숨김, A4 대응)
- 한글 웹폰트(Pretendard) `@font-face`

### 반응형 원칙

모바일 우선. 기본 클래스는 좁은 화면 기준으로 쓰고 `md:` → `lg:`로 확장합니다. 검증 폭은 375px / 768px / 1280px입니다.

## 저장소 루트의 자동 시작 스크립트 (이력서와 무관)

이 디렉터리는 이력서 소스인 동시에 **원격 제어용 Claude Code 세션의 작업 디렉터리**로도 쓰입니다. 루트에 있는 `autostart.*` 파일은 이력서와 관계가 없고, Git에도 추적되지 않습니다.

- 실제로 부팅 시 실행되는 파일은 저장소가 아니라 Windows 시작프로그램 폴더의 `%APPDATA%\Microsoft\Windows\Start Menu\Programs\Startup\autostart.bat`입니다. 90초 대기 후 이 디렉터리에서 `claude remote-control --name 'HomePC' --permission-mode bypassPermissions`를 띄웁니다.
- `autostart.bat.backup` — 위 파일을 수정하기 전 백업본
- `autostart.new.bat` — 배포 전 후보본. Unity 에디터를 먼저 띄우고 MCP 브릿지 포트(`127.0.0.1:6400`)가 LISTENING이 될 때까지 최대 180초 대기한 뒤 Claude Code를 실행합니다. Unity나 브릿지가 실패해도 Claude Code는 **반드시** 실행하는 구조입니다(원격 접속 생명줄).

이 스크립트를 수정할 때는 저장소 안의 파일만 고쳐도 동작이 바뀌지 않습니다. 시작프로그램 폴더로 복사해야 반영됩니다.

## Unity MCP 연동

세션에 `UnityMCP` MCP 서버가 붙어 있지만, 대상 Unity 프로젝트는 이 저장소가 아니라 **`C:\Users\USER\YemoMCP`**(Unity 6000.5.6f1, URP)입니다. 이 저장소에는 Unity 프로젝트가 없습니다.

- 에디터 실행: `C:\Program Files\Unity\Hub\Editor\6000.5.6f1\Editor\Unity.exe -projectPath C:\Users\USER\YemoMCP`
- 부팅 후 MCP 브릿지가 포트 6400에 뜨기까지 약 40초 걸립니다. `mcpforunity://instances`로 연결을 확인하세요.
- `mcpforunity://editor/state`는 플레이 모드 전환 중 스냅샷이 멈춰 `stale`로 남는 경우가 있습니다. 재생 여부는 `execute_code`로 `Application.isPlaying`을 직접 조회해 교차 확인하는 편이 확실합니다.

## 작업 시 주의

- 새 섹션을 추가할 때는 `id`를 부여해야 합니다. 네비게이션 앵커와 `IntersectionObserver` 기반 스크롤 스파이가 `id`에 의존합니다.
- 다크모드가 있으므로 색상 클래스는 항상 `dark:` 변형을 같이 지정하고, 양쪽 모두에서 명도 대비 4.5:1을 확인합니다.
- 이력서 내용은 Phase 8에서 채웁니다. 그 전까지는 더미 텍스트로 구조를 완성합니다.
