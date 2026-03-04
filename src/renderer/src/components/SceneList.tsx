interface Scene {
  id: number
  text: string
  imagePrompt: string
  duration?: number
}

interface Props {
  scenes: Scene[]
  onUpdate: (scenes: Scene[]) => void
}

function SceneList({ scenes, onUpdate }: Props): JSX.Element {
  if (scenes.length === 0) {
    return (
      <div className="scene-empty">
        아직 분석된 장면이 없습니다. 대본을 입력하고 분석해주세요.
      </div>
    )
  }

  const handlePromptChange = (id: number, newPrompt: string): void => {
    onUpdate(
      scenes.map((s) => (s.id === id ? { ...s, imagePrompt: newPrompt } : s))
    )
  }

  return (
    <div className="scene-list">
      {scenes.map((scene) => (
        <div key={scene.id} className="scene-card">
          <div className="scene-header">
            <span className="scene-number">장면 {scene.id}</span>
            <span className="scene-duration">
              {scene.duration ? `${scene.duration}초` : ''}
            </span>
          </div>
          <div className="scene-text">{scene.text}</div>
          <div className="scene-prompt-label">이미지 프롬프트 (수정 가능)</div>
          <input
            className="scene-prompt"
            value={scene.imagePrompt}
            onChange={(e) => handlePromptChange(scene.id, e.target.value)}
          />
        </div>
      ))}
    </div>
  )
}

export default SceneList
