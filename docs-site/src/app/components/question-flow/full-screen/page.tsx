'use client'

import { useRouter } from 'next/navigation'
import { QuestionFlow } from '@refraction-ui/react-question-flow'
import { Mark } from '@/components/icons'
import { SURVEY } from '../definitions'

/** The survey over the whole screen, with no frame of this site around it. */
export default function FullScreenQuestionFlowPage() {
  const router = useRouter()
  return (
    <main>
      <h1 className="sr-only">Survey</h1>
      <QuestionFlow
        fullScreen
        definition={SURVEY}
        logo={
          <span className="flex items-center gap-2 font-semibold">
            <Mark width={20} height={20} />
            Survey
          </span>
        }
        onClose={() => router.push('/components/question-flow')}
      />
    </main>
  )
}
