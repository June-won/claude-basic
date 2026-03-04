export interface TTSResult {
  audioPath: string
  duration: number
}

async function generateWithTypecast(
  text: string,
  voice: string,
  apiKey: string
): Promise<TTSResult> {
  console.log('[TTS] 타입캐스트 생성 요청:', { text: text.substring(0, 50), voice })
  // TODO: 타입캐스트 API 연동
  throw new Error('타입캐스트 API 연동이 아직 구현되지 않았습니다.')
}

async function generateWithElevenLabs(
  text: string,
  voice: string,
  apiKey: string
): Promise<TTSResult> {
  console.log('[TTS] ElevenLabs 생성 요청:', { text: text.substring(0, 50), voice })
  // TODO: ElevenLabs API 연동
  throw new Error('ElevenLabs API 연동이 아직 구현되지 않았습니다.')
}

export async function generateSpeech(
  text: string,
  voice: string,
  provider: string,
  apiKey: string
): Promise<TTSResult> {
  switch (provider) {
    case 'typecast':
      return generateWithTypecast(text, voice, apiKey)
    case 'elevenlabs':
      return generateWithElevenLabs(text, voice, apiKey)
    default:
      throw new Error(`지원하지 않는 TTS 프로바이더: ${provider}`)
  }
}
