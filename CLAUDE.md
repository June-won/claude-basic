# Auto RAID Studio

## 프로젝트 개요

- **서비스명:** Auto RAID Studio — 영상 자동 제작 툴
- **목적:** 대본 입력 → AI 장면 분석 → 이미지/TTS 생성 → FFmpeg로 영상 합성 → 최종 mp4 출력
- **대상:** RAID 수강생 100~300명 배포
- **형태:** Electron 데스크톱 앱 (Windows 우선)

## 기술 스택

| 영역 | 기술 |
|------|------|
| 프레임워크 | Electron + electron-vite |
| 프론트엔드 | React 18 + TypeScript |
| 번들러 | Vite 5 |
| 영상 처리 | FFmpeg (fluent-ffmpeg) |
| 패키징 | electron-builder (.exe) |
| 설정 저장 | electron-store (로컬) |

## 디렉토리 구조

```
src/
├── main/                # Electron 메인 프로세스
│   ├── index.ts         # 앱 진입점, 윈도우 생성
│   ├── ipc.ts           # IPC 핸들러 등록
│   └── modules/         # 백엔드 모듈 (API 호출)
│       ├── llm.ts       # 대본 분석 (Claude, GPT)
│       ├── image.ts     # 이미지 생성 (나노바나나)
│       ├── tts.ts       # TTS (타입캐스트, ElevenLabs)
│       └── video.ts     # FFmpeg 영상 생성/병합
├── preload/             # 프리로드 스크립트
│   ├── index.ts         # IPC 브릿지
│   └── index.d.ts       # 타입 선언
└── renderer/            # React UI
    ├── index.html
    └── src/
        ├── App.tsx      # 메인 앱 (탭 네비게이션)
        └── components/  # UI 컴포넌트
presets/                 # 스타일 프리셋 (외부 JSON)
templates/               # 영상 템플릿
```

## 모듈 설계 원칙

**갈아끼우기 가능한 구조.** 각 모듈(LLM, Image, TTS, Video)은:
1. 공통 인터페이스(타입) 정의
2. 프로바이더별 구현 함수
3. switch문으로 프로바이더 선택

새 프로바이더 추가 시 구현 함수 + switch case만 추가하면 됨.

## 환경변수

API 키는 `electron-store`로 로컬 저장. `.env`는 개발용으로만 사용.

```
ANTHROPIC_API_KEY=    # Claude API
OPENAI_API_KEY=       # GPT API
NANOBANANA_API_KEY=   # 나노바나나
TYPECAST_API_KEY=     # 타입캐스트
ELEVENLABS_API_KEY=   # ElevenLabs
```

## 개발/실행

```bash
npm install
npm run dev          # 개발 모드
npm run build        # 빌드
npm run package      # .exe 패키징
```
