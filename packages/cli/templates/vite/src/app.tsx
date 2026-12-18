import { Button, Card, CardContent, CardDescription, CardHeader, CardTitle } from '@refraction-ui/react'
import { useState } from 'react'

export function App() {
  const [count, setCount] = useState(0)
  return (
    <main className="mx-auto max-w-lg p-8">
      <Card>
        <CardHeader>
          <CardTitle>{{name}}</CardTitle>
          <CardDescription>Edit src/app.tsx to start.</CardDescription>
        </CardHeader>
        <CardContent>
          <Button onClick={() => setCount(count + 1)}>Clicked {count} times</Button>
        </CardContent>
      </Card>
    </main>
  )
}
