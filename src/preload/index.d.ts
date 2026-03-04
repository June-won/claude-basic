import { ElectronAPI } from '@electron-toolkit/preload'

interface Scene {
  id: number
  text: string
  imagePrompt: string
  duration?: number
}

interface AnalysisResult {
  scenes: Scene[]
  totalDuration: number
}

interface Api {
  settings: {
    get(key: string): Promise<unknown>
    set(key: string, value: unknown): Promise<void>
    getAll(): Promise<Record<string, unknown>>
  }
  llm: {
    analyzeScript(script: string, provider: string): Promise<AnalysisResult>
  }
  image: {
    generate(prompt: string, style: string, provider: string): Promise<string>
  }
  tts: {
    generate(text: string, voice: string, provider: string): Promise<string>
  }
  video: {
    renderScene(imagePath: string, audioPath: string, subtitle: string, outputPath: string): Promise<string>
    merge(clipPaths: string[], outputPath: string): Promise<string>
  }
}

declare global {
  interface Window {
    electron: ElectronAPI
    api: Api
  }
}
