import Anthropic from '@anthropic-ai/sdk'
import OpenAI from 'openai'

export interface Scene {
  id: number
  text: string
  imagePrompt: string
  duration?: number
}

export interface AnalysisResult {
  scenes: Scene[]
  totalDuration: number
}

const SYSTEM_PROMPT = `당신은 영상 제작 전문가입니다. 사용자가 제공한 대본을 분석하여 장면별로 분할하고, 각 장면에 맞는 이미지 생성 프롬프트를 만들어주세요.

반드시 아래 JSON 형식으로만 응답하세요:
{
  "scenes": [
    {
      "id": 1,
      "text": "장면의 대본 텍스트",
      "imagePrompt": "English image generation prompt describing the visual scene",
      "duration": 5
    }
  ]
}

규칙:
- 자연스러운 장면 전환 지점에서 분할
- imagePrompt는 반드시 영어로 작성
- imagePrompt는 구체적이고 시각적으로 묘사
- duration은 해당 대본의 예상 읽기 시간(초)
- JSON만 응답. 다른 텍스트 금지`

async function analyzeWithClaude(script: string, apiKey: string): Promise<AnalysisResult> {
  const client = new Anthropic({ apiKey })
  const message = await client.messages.create({
    model: 'claude-sonnet-4-20250514',
    max_tokens: 4096,
    system: SYSTEM_PROMPT,
    messages: [{ role: 'user', content: script }]
  })

  const content = message.content[0]
  if (content.type !== 'text') throw new Error('예상치 못한 응답 형식')

  const result = JSON.parse(content.text) as { scenes: Scene[] }
  const totalDuration = result.scenes.reduce((sum, s) => sum + (s.duration || 5), 0)
  return { scenes: result.scenes, totalDuration }
}

async function analyzeWithOpenAI(script: string, apiKey: string): Promise<AnalysisResult> {
  const client = new OpenAI({ apiKey })
  const completion = await client.chat.completions.create({
    model: 'gpt-4o',
    messages: [
      { role: 'system', content: SYSTEM_PROMPT },
      { role: 'user', content: script }
    ],
    response_format: { type: 'json_object' }
  })

  const text = completion.choices[0]?.message?.content
  if (!text) throw new Error('OpenAI 응답이 비어있습니다.')

  const result = JSON.parse(text) as { scenes: Scene[] }
  const totalDuration = result.scenes.reduce((sum, s) => sum + (s.duration || 5), 0)
  return { scenes: result.scenes, totalDuration }
}

export async function analyzeScript(
  script: string,
  provider: string,
  apiKey: string
): Promise<AnalysisResult> {
  switch (provider) {
    case 'claude':
      return analyzeWithClaude(script, apiKey)
    case 'openai':
      return analyzeWithOpenAI(script, apiKey)
    default:
      throw new Error(`지원하지 않는 LLM 프로바이더: ${provider}`)
  }
}
