import * as React from 'react'
import type { FileEntry } from '@refraction-ui/react-file-upload'
import type { JsonValue, Question } from '@refraction-ui/question-flow'
import { devWarn } from '@refraction-ui/shared'

export type UploadFile = (
  file: File,
  context: { onProgress(percent: number): void; signal: AbortSignal },
) => Promise<JsonValue>

interface Held {
  entry: FileEntry
  value?: JsonValue
  controller?: AbortController
}

export interface Uploads {
  files(question: Question, answer: JsonValue | undefined): FileEntry[]
  change(question: Question, answer: JsonValue | undefined, files: FileEntry[]): void
  retry(question: Question, file: FileEntry): void
  busy(questionId: string): boolean
  failed(questionId: string): boolean
}

/** Files already stored, as rows of the list: a resumed response has no `File`. */
function storedEntries(questionId: string, answer: JsonValue | undefined, name: (at: number) => string): Held[] {
  return (Array.isArray(answer) ? answer : []).map((value, i) => {
    const meta = value !== null && typeof value === 'object' && !Array.isArray(value) ? value : {}
    return {
      value,
      entry: {
        id: `${questionId}-stored-${i}`,
        name: typeof meta.name === 'string' ? meta.name : name(i),
        size: typeof meta.size === 'number' ? meta.size : 0,
        type: typeof meta.type === 'string' ? meta.type : '',
        progress: 100,
        status: 'complete',
      },
    }
  })
}

/**
 * The files of every file question. They live with the flow, so an upload goes
 * on while a person is at another question. The answer is what the app's upload
 * returned, never the file.
 */
export function useUploads(
  upload: UploadFile | undefined,
  setAnswer: (questionId: string, value: JsonValue) => void,
  name: (at: number) => string,
  failedWords: string,
): Uploads {
  const held = React.useRef(new Map<string, Held[]>())
  const [, render] = React.useReducer((n: number) => n + 1, 0)
  const latest = React.useRef({ upload, setAnswer })
  latest.current = { upload, setAnswer }

  React.useEffect(
    () => () => {
      for (const list of held.current.values()) for (const one of list) one.controller?.abort()
    },
    [],
  )

  const listOf = (question: Question, answer: JsonValue | undefined) => {
    let list = held.current.get(question.id)
    if (!list) held.current.set(question.id, (list = storedEntries(question.id, answer, name)))
    return list
  }

  const publish = (questionId: string) => {
    const values = (held.current.get(questionId) ?? []).flatMap((one) => (one.value === undefined ? [] : [one.value]))
    latest.current.setAnswer(questionId, values)
    render()
  }

  const send = (questionId: string, id: string) => {
    const find = () => held.current.get(questionId)?.find((one) => one.entry.id === id)
    const one = find()
    const file = one?.entry.file
    if (!one || !file) return
    const update = (entry: Partial<FileEntry>) => {
      const now = find()
      if (now) now.entry = { ...now.entry, ...entry }
    }
    const send = latest.current.upload
    if (!send) {
      devWarn('react-question-flow/upload', 'A file question needs `uploadFile`; without it the file is not kept.')
      update({ status: 'error', error: failedWords })
      render()
      return
    }
    const controller = new AbortController()
    one.controller = controller
    update({ status: 'uploading', progress: 0, error: undefined })
    render()
    Promise.resolve()
      .then(() =>
        send(file, {
          signal: controller.signal,
          onProgress: (progress) => {
            if (controller.signal.aborted) return
            update({ progress })
            render()
          },
        }),
      )
      .then(
        (value) => {
          const now = find()
          if (controller.signal.aborted || !now) return
          now.value = value
          update({ status: 'complete', progress: 100 })
          publish(questionId)
        },
        () => {
          if (controller.signal.aborted) return
          update({ status: 'error', error: failedWords })
          render()
        },
      )
  }

  return {
    files: (question, answer) => listOf(question, answer).map(({ entry }) => entry),
    change(question, answer, files) {
      const list = listOf(question, answer)
      for (const one of list) {
        if (!files.some((file) => file.id === one.entry.id)) one.controller?.abort()
      }
      const added: string[] = []
      held.current.set(
        question.id,
        files.map((file) => {
          const known = list.find((one) => one.entry.id === file.id)
          if (known) return known
          added.push(file.id)
          return { entry: file }
        }),
      )
      publish(question.id)
      for (const id of added) send(question.id, id)
    },
    retry: (question, file) => send(question.id, file.id),
    busy: (questionId) => !!held.current.get(questionId)?.some(({ entry }) => entry.status === 'uploading'),
    failed: (questionId) => !!held.current.get(questionId)?.some(({ entry }) => entry.status === 'error'),
  }
}
