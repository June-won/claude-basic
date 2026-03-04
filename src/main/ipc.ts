import { ipcMain } from 'electron'
import Store from 'electron-store'
import { analyzeScript } from './modules/llm'
import { generateImage } from './modules/image'
import { generateSpeech } from './modules/tts'
import { renderScene, mergeScenes } from './modules/video'

const store = new Store()

export function registerIpcHandlers(): void {
  // === 설정 관리 ===
  ipcMain.handle('settings:get', (_event, key: string) => {
    return store.get(key)
  })

  ipcMain.handle('settings:set', (_event, key: string, value: unknown) => {
    store.set(key, value)
  })

  ipcMain.handle('settings:getAll', () => {
    return store.store
  })

  // === LLM: 대본 분석 ===
  ipcMain.handle(
    'llm:analyzeScript',
    async (_event, script: string, provider: string) => {
      const apiKey = store.get(`apiKeys.${provider}`) as string
      if (!apiKey) throw new Error(`${provider} API 키가 설정되지 않았습니다.`)
      return analyzeScript(script, provider, apiKey)
    }
  )

  // === 이미지 생성 ===
  ipcMain.handle(
    'image:generate',
    async (_event, prompt: string, style: string, provider: string) => {
      const apiKey = store.get(`apiKeys.${provider}`) as string
      if (!apiKey) throw new Error(`${provider} API 키가 설정되지 않았습니다.`)
      return generateImage(prompt, style, provider, apiKey)
    }
  )

  // === TTS 음성 생성 ===
  ipcMain.handle(
    'tts:generate',
    async (_event, text: string, voice: string, provider: string) => {
      const apiKey = store.get(`apiKeys.${provider}`) as string
      if (!apiKey) throw new Error(`${provider} API 키가 설정되지 않았습니다.`)
      return generateSpeech(text, voice, provider, apiKey)
    }
  )

  // === 영상 생성 ===
  ipcMain.handle(
    'video:renderScene',
    async (_event, imagePath: string, audioPath: string, subtitle: string, outputPath: string) => {
      return renderScene(imagePath, audioPath, subtitle, outputPath)
    }
  )

  ipcMain.handle(
    'video:merge',
    async (_event, clipPaths: string[], outputPath: string) => {
      return mergeScenes(clipPaths, outputPath)
    }
  )
}
