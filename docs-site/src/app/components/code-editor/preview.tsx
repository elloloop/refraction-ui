import type * as React from 'react'
import { CodeEditor } from '@refraction-ui/react-code-editor'

const code = `SELECT city, count(*) AS orders, sum(total) AS sales
FROM orders
WHERE total > 100
GROUP BY city
ORDER BY sales DESC;`

/** What the components page shows for CodeEditor. */
export default function Preview() {
  return (
    <div className="stage-lift w-full" style={{ '--rfr-code-editor-height': '8rem' } as React.CSSProperties}>
      <CodeEditor
        value={code}
        onChange={() => {}}
        language="sql"
        actions={[
          { label: 'Format', onClick: () => {} },
          { label: 'Run', onClick: () => {} },
        ]}
      />
    </div>
  )
}
