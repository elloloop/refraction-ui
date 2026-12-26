'use client'

import * as React from 'react'
import { Badge } from '@refraction-ui/react-badge'
import { SortableList } from '@refraction-ui/react-sortable-list'

interface SortableListExamplesProps {
  section: 'basic' | 'custom-row' | 'keyboard-note' | 'disabled'
}

export function SortableListExamples({ section }: SortableListExamplesProps) {
  if (section === 'basic') {
    return <BasicExample />
  }
  if (section === 'custom-row') {
    return <CustomRowExample />
  }
  if (section === 'keyboard-note') {
    return <KeyboardNoteExample />
  }
  if (section === 'disabled') {
    return <DisabledExample />
  }
  return null
}

interface SimpleItem {
  id: string
  label: string
}

function BasicExample() {
  const [items, setItems] = React.useState<SimpleItem[]>([
    { id: 'call', label: 'First call' },
    { id: 'technical', label: 'Technical interview' },
    { id: 'task', label: 'Take-home task' },
    { id: 'final', label: 'Final interview' },
  ])

  return (
    <div className="max-w-md">
      <SortableList
        items={items}
        getKey={(item) => item.id}
        onReorder={setItems}
        renderItem={(item) => item.label}
      />
    </div>
  )
}

interface FieldItem {
  id: string
  type: string
  label: string
  required: boolean
}

function CustomRowExample() {
  const [fields, setFields] = React.useState<FieldItem[]>([
    { id: 'f1', type: 'text', label: 'Full name', required: true },
    { id: 'f2', type: 'email', label: 'Work email', required: true },
    { id: 'f3', type: 'select', label: 'Department', required: false },
    { id: 'f4', type: 'textarea', label: 'Notes', required: false },
  ])

  return (
    <div className="max-w-md">
      <SortableList
        items={fields}
        getKey={(item) => item.id}
        onReorder={setFields}
        renderItem={(item) => (
          <div className="flex items-center gap-3 min-w-0">
            <span className="truncate">{item.label}</span>
            <Badge variant="secondary" size="sm">{item.type}</Badge>
            {item.required && (
              <span className="ms-auto shrink-0 text-xs text-muted-foreground">Required</span>
            )}
          </div>
        )}
      />
    </div>
  )
}

function KeyboardNoteExample() {
  const [items, setItems] = React.useState<SimpleItem[]>([
    { id: 'milk', label: 'Buy milk and coffee' },
    { id: 'parcel', label: 'Post the parcel' },
    { id: 'library', label: 'Return the library books' },
  ])

  return (
    <div className="max-w-md">
      <SortableList
        items={items}
        getKey={(item) => item.id}
        onReorder={setItems}
        renderItem={(item) => item.label}
      />
    </div>
  )
}

function DisabledExample() {
  return (
    <div className="max-w-md">
      <SortableList
        items={['Design review', 'Build', 'Release']}
        getKey={(item) => item}
        renderItem={(item) => item}
        disabled
      />
    </div>
  )
}
