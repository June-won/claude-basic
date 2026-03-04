import { useState } from 'react'
import ScriptInput from './components/ScriptInput'
import SceneList from './components/SceneList'
import Settings from './components/Settings'

type Tab = 'script' | 'scenes' | 'settings'

interface Scene {
  id: number
  text: string
  imagePrompt: string
  duration?: number
}

function App(): JSX.Element {
  const [activeTab, setActiveTab] = useState<Tab>('script')
  const [scenes, setScenes] = useState<Scene[]>([])
  const [isProcessing, setIsProcessing] = useState(false)

  const handleAnalyze = async (script: string): Promise<void> => {
    setIsProcessing(true)
    try {
      const result = await window.api.llm.analyzeScript(script, 'claude')
      setScenes(result.scenes)
      setActiveTab('scenes')
    } catch (error) {
      alert(`분석 실패: ${error instanceof Error ? error.message : '알 수 없는 오류'}`)
    } finally {
      setIsProcessing(false)
    }
  }

  const tabs: { key: Tab; label: string }[] = [
    { key: 'script', label: '1. 대본 입력' },
    { key: 'scenes', label: '2. 장면 편집' },
    { key: 'settings', label: '설정' }
  ]

  return (
    <div className="app">
      <header className="app-header">
        <h1 className="app-title">Auto RAID Studio</h1>
        <nav className="tabs">
          {tabs.map((tab) => (
            <button
              key={tab.key}
              className={`tab ${activeTab === tab.key ? 'active' : ''}`}
              onClick={() => setActiveTab(tab.key)}
            >
              {tab.label}
            </button>
          ))}
        </nav>
      </header>

      <main className="app-content">
        {activeTab === 'script' && (
          <ScriptInput onAnalyze={handleAnalyze} isProcessing={isProcessing} />
        )}
        {activeTab === 'scenes' && (
          <SceneList scenes={scenes} onUpdate={setScenes} />
        )}
        {activeTab === 'settings' && <Settings />}
      </main>
    </div>
  )
}

export default App
