import { useState } from 'react'

interface Props {
  onAnalyze: (script: string) => Promise<void>
  isProcessing: boolean
}

function ScriptInput({ onAnalyze, isProcessing }: Props): JSX.Element {
  const [script, setScript] = useState('')

  const handleSubmit = (): void => {
    if (!script.trim()) return
    onAnalyze(script)
  }

  return (
    <div className="script-input">
      <textarea
        className="script-textarea"
        placeholder={'대본을 여기에 붙여넣으세요.\n\nAI가 자동으로 장면을 분할하고, 각 장면에 맞는 이미지 프롬프트를 생성합니다.'}
        value={script}
        onChange={(e) => setScript(e.target.value)}
        disabled={isProcessing}
      />
      <div className="script-actions">
        <button
          className="btn btn-primary"
          onClick={handleSubmit}
          disabled={!script.trim() || isProcessing}
        >
          {isProcessing ? '분석 중...' : '장면 분석하기'}
        </button>
      </div>
    </div>
  )
}

export default ScriptInput
