'use client'
import { useState } from 'react'
import { CodeEditor } from '@refraction-ui/react-code-editor'

const QUERY = `SELECT city, count(*) AS orders, sum(total) AS sales
FROM orders
WHERE created_at >= '2026-01-01'
GROUP BY city
ORDER BY sales DESC
LIMIT 10;`

const SETTINGS = `{
  "name": "storefront",
  "region": "eu-west",
  "replicas": 2,
  "cache": { "ttl": 300 }
}`

const DISCOUNT = `export function discount(total, code) {
  if (code === 'SPRING') return total * 0.9
  return total
}`

interface CodeEditorExamplesProps {
  section: 'main' | 'empty' | 'readonly' | 'themes'
}

export function CodeEditorExamples({ section }: CodeEditorExamplesProps) {
  const [query, setQuery] = useState(QUERY)
  const [template, setTemplate] = useState('')
  const [code, setCode] = useState(DISCOUNT)

  return (
    <div className="rounded-xl border border-border bg-card p-4 sm:p-8">
      {section === 'main' && (
        <CodeEditor
          value={query}
          onChange={setQuery}
          language="sql"
          actions={[
            { label: 'Clear', onClick: () => setQuery('') },
            { label: 'Reset', onClick: () => setQuery(QUERY) },
          ]}
        />
      )}
      {section === 'empty' && (
        <CodeEditor
          value={template}
          onChange={setTemplate}
          language="html"
          placeholder="<p>Hello {{ name }}, your order is on its way.</p>"
        />
      )}
      {section === 'readonly' && <CodeEditor value={SETTINGS} language="json" readOnly />}
      {section === 'themes' && <CodeEditor value={code} onChange={setCode} language="javascript" theme="dark" />}
    </div>
  )
}
