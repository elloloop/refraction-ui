'use client'

import { createContext, useContext, useState, useEffect, ReactNode } from 'react'

export type Framework = 'react' | 'astro'

interface FrameworkContextType {
  framework: Framework
  setFramework: (framework: Framework) => void
}

const FrameworkContext = createContext<FrameworkContextType>({
  framework: 'react',
  setFramework: () => {},
})

export function FrameworkProvider({ children }: { children: ReactNode }) {
  const [framework, setFrameworkState] = useState<Framework>('react')

  useEffect(() => {
    try {
      const saved = localStorage.getItem('rfr-framework') as Framework
      if (saved) setFrameworkState(saved)
    } catch {
      // A browser that keeps nothing starts with React.
    }
  }, [])

  const setFramework = (f: Framework) => {
    setFrameworkState(f)
    try {
      localStorage.setItem('rfr-framework', f)
    } catch {
      // The choice holds until the page is left.
    }
  }

  return (
    <FrameworkContext.Provider value={{ framework, setFramework }}>
      {children}
    </FrameworkContext.Provider>
  )
}

export function useFramework() {
  return useContext(FrameworkContext)
}
