import { useState, useEffect } from 'react'

interface ApiKeys {
  claude: string
  openai: string
  nanobanana: string
  typecast: string
  elevenlabs: string
}

const defaultKeys: ApiKeys = {
  claude: '',
  openai: '',
  nanobanana: '',
  typecast: '',
  elevenlabs: ''
}

function Settings(): JSX.Element {
  const [keys, setKeys] = useState<ApiKeys>(defaultKeys)
  const [saved, setSaved] = useState(false)

  useEffect(() => {
    window.api.settings.get('apiKeys').then((stored) => {
      if (stored) setKeys({ ...defaultKeys, ...(stored as Partial<ApiKeys>) })
    })
  }, [])

  const handleSave = async (): Promise<void> => {
    await window.api.settings.set('apiKeys', keys)
    setSaved(true)
    setTimeout(() => setSaved(false), 2000)
  }

  const fields: { key: keyof ApiKeys; label: string }[] = [
    { key: 'claude', label: 'Claude API Key (Anthropic)' },
    { key: 'openai', label: 'OpenAI API Key' },
    { key: 'nanobanana', label: '나노바나나 API Key' },
    { key: 'typecast', label: '타입캐스트 API Key' },
    { key: 'elevenlabs', label: 'ElevenLabs API Key' }
  ]

  return (
    <div className="settings">
      <div className="settings-section">
        <h2>API 키 설정</h2>
        {fields.map(({ key, label }) => (
          <div key={key} className="setting-field">
            <label className="setting-label">{label}</label>
            <input
              className="setting-input"
              type="password"
              placeholder="sk-..."
              value={keys[key]}
              onChange={(e) => setKeys({ ...keys, [key]: e.target.value })}
            />
          </div>
        ))}
      </div>

      <div className="settings-save">
        <button className="btn btn-primary" onClick={handleSave}>
          저장
        </button>
        {saved && <span className="save-msg">저장되었습니다.</span>}
      </div>
    </div>
  )
}

export default Settings
