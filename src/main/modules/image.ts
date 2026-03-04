export interface ImageGenerationResult {
  imagePath: string
  width: number
  height: number
}

async function generateWithNanobanana(
  prompt: string,
  style: string,
  apiKey: string
): Promise<ImageGenerationResult> {
  const styledPrompt = style ? `${style}, ${prompt}` : prompt
  console.log('[Image] 나노바나나 생성 요청:', { prompt: styledPrompt })
  // TODO: 나노바나나 API 엔드포인트 및 스펙 확인 후 구현
  throw new Error('나노바나나 API 연동이 아직 구현되지 않았습니다.')
}

export async function generateImage(
  prompt: string,
  style: string,
  provider: string,
  apiKey: string
): Promise<ImageGenerationResult> {
  switch (provider) {
    case 'nanobanana':
      return generateWithNanobanana(prompt, style, apiKey)
    default:
      throw new Error(`지원하지 않는 이미지 프로바이더: ${provider}`)
  }
}
