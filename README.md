# Auto RAID Studio

영상 자동 제작 데스크톱 앱

대본 입력 → AI 장면 분석 → 이미지 생성 + TTS 생성 → 영상 합성 → 최종 mp4 출력

## 빠른 시작

```bash
npm install
npm run dev
```

## 사전 요구사항

- Node.js 20+
- FFmpeg (시스템에 설치 필요)

## API 키 설정

앱 실행 후 **설정** 탭에서 API 키를 입력:

- **Claude API** 또는 **OpenAI API** — 대본 장면 분석
- **나노바나나 API** — 이미지 생성
- **타입캐스트** 또는 **ElevenLabs** — TTS 음성 생성

## 기술 스택

- Electron + React + TypeScript
- electron-vite (빌드)
- FFmpeg (영상 합성)
- electron-builder (패키징)
