import * as React from 'react'
import { devWarn } from '@refraction-ui/shared'
import {
  createAI,
  type AIConfig,
  type AIAPI,
  type AIProvider as AIProviderInterface,
  type GenerateOptions,
} from '@refraction-ui/ai'

export interface AIContextValue {
  generateText: (prompt: string, opts?: GenerateOptions) => Promise<string>
  generateJSON: <T = unknown>(prompt: string, opts?: GenerateOptions) => Promise<T>
  providers: string[]
  isGenerating: boolean
}

const AIContext = React.createContext<AIContextValue | null>(null)

export interface AIProviderProps extends AIConfig {
  children: React.ReactNode
  /** Pre-register providers by name */
  providers?: Record<string, AIProviderInterface>
}

/**
 * AIProvider — wraps your app with AI context.
 *
 * ```tsx
 * <AIProvider default="openai" providers={{ openai: myOpenAIProvider }}>
 *   <App />
 * </AIProvider>
 * ```
 */
export function AIProvider({ children, providers: providerMap, ...config }: AIProviderProps) {
  const aiRef = React.useRef<AIAPI | null>(null)

  if (!aiRef.current) {
    aiRef.current = createAI(config)
    if (providerMap) {
      for (const [name, provider] of Object.entries(providerMap)) {
        aiRef.current.addProvider(name, provider)
      }
    }
  }

  // Counted, so that the first of two requests to finish does not say that none is running.
  const [running, setRunning] = React.useState(0)
  const isGenerating = running > 0
  const [providerNames] = React.useState<string[]>(() => aiRef.current!.providers)

  const value = React.useMemo<AIContextValue>(
    () => ({
      generateText: async (prompt, opts) => {
        setRunning((count) => count + 1)
        try {
          return await aiRef.current!.generateText(prompt, opts)
        } finally {
          setRunning((count) => count - 1)
        }
      },
      generateJSON: async <T = unknown,>(prompt: string, opts?: GenerateOptions) => {
        setRunning((count) => count + 1)
        try {
          return await aiRef.current!.generateJSON<T>(prompt, opts)
        } finally {
          setRunning((count) => count - 1)
        }
      },
      providers: providerNames,
      isGenerating,
    }),
    [providerNames, isGenerating],
  )

  return React.createElement(AIContext.Provider, { value }, children)
}

/**
 * useAI — access AI generation methods and state.
 * Must be used within <AIProvider>.
 */
export function useAI(): AIContextValue {
  const ctx = React.useContext(AIContext)
  if (!ctx) {
    devWarn(
      'react-ai/use-ai-outside-provider',
      'useAI() was called outside an <AIProvider>. Wrap your app (or the consuming subtree) in <AIProvider> so the AI context is available.',
    )
    throw new Error('useAI must be used within an <AIProvider>')
  }
  return ctx
}
