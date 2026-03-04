import ffmpeg from 'fluent-ffmpeg'
import { existsSync } from 'fs'

export function renderScene(
  imagePath: string,
  audioPath: string,
  _subtitle: string,
  outputPath: string
): Promise<string> {
  return new Promise((resolve, reject) => {
    if (!existsSync(imagePath)) {
      return reject(new Error(`이미지 파일을 찾을 수 없습니다: ${imagePath}`))
    }
    if (!existsSync(audioPath)) {
      return reject(new Error(`음성 파일을 찾을 수 없습니다: ${audioPath}`))
    }

    ffmpeg()
      .input(imagePath)
      .loop()
      .input(audioPath)
      .outputOptions([
        '-c:v libx264',
        '-tune stillimage',
        '-c:a aac',
        '-b:a 192k',
        '-pix_fmt yuv420p',
        '-shortest'
      ])
      .output(outputPath)
      .on('end', () => resolve(outputPath))
      .on('error', (err) => reject(new Error(`영상 렌더링 실패: ${err.message}`)))
      .run()
  })
}

export function mergeScenes(
  clipPaths: string[],
  outputPath: string
): Promise<string> {
  return new Promise((resolve, reject) => {
    if (clipPaths.length === 0) {
      return reject(new Error('병합할 클립이 없습니다.'))
    }

    const command = ffmpeg()

    for (const clip of clipPaths) {
      if (!existsSync(clip)) {
        return reject(new Error(`클립 파일을 찾을 수 없습니다: ${clip}`))
      }
      command.input(clip)
    }

    const filterInputs = clipPaths.map((_, i) => `[${i}:v:0][${i}:a:0]`).join('')
    const filterComplex = `${filterInputs}concat=n=${clipPaths.length}:v=1:a=1[outv][outa]`

    command
      .complexFilter(filterComplex)
      .outputOptions(['-map [outv]', '-map [outa]', '-c:v libx264', '-c:a aac'])
      .output(outputPath)
      .on('end', () => resolve(outputPath))
      .on('error', (err) => reject(new Error(`영상 병합 실패: ${err.message}`)))
      .run()
  })
}
