import { contextBridge, ipcRenderer } from 'electron'
import { electronAPI } from '@electron-toolkit/preload'

const api = {
  settings: {
    get: (key: string) => ipcRenderer.invoke('settings:get', key),
    set: (key: string, value: unknown) => ipcRenderer.invoke('settings:set', key, value),
    getAll: () => ipcRenderer.invoke('settings:getAll')
  },
  llm: {
    analyzeScript: (script: string, provider: string) =>
      ipcRenderer.invoke('llm:analyzeScript', script, provider)
  },
  image: {
    generate: (prompt: string, style: string, provider: string) =>
      ipcRenderer.invoke('image:generate', prompt, style, provider)
  },
  tts: {
    generate: (text: string, voice: string, provider: string) =>
      ipcRenderer.invoke('tts:generate', text, voice, provider)
  },
  video: {
    renderScene: (imagePath: string, audioPath: string, subtitle: string, outputPath: string) =>
      ipcRenderer.invoke('video:renderScene', imagePath, audioPath, subtitle, outputPath),
    merge: (clipPaths: string[], outputPath: string) =>
      ipcRenderer.invoke('video:merge', clipPaths, outputPath)
  }
}

if (process.contextIsolated) {
  try {
    contextBridge.exposeInMainWorld('electron', electronAPI)
    contextBridge.exposeInMainWorld('api', api)
  } catch (error) {
    console.error(error)
  }
} else {
  // @ts-ignore
  window.electron = electronAPI
  // @ts-ignore
  window.api = api
}
