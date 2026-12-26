import { EditorTabs } from '@refraction-ui/react-editor-tabs'

export const files = (
  <div>
    <EditorTabs
      aria-label="Open files"
      tabs={[
        { id: 'main', label: 'main.py', dirty: true, closable: true },
        { id: 'tests', label: 'tests.py', closable: true },
        { id: 'readme', label: 'README.md' },
      ]}
      activeId="main"
      onSelect={() => {}}
      onClose={() => {}}
    />
    <div role="tabpanel" id="tabpanel-main" aria-labelledby="tab-main">
      print(greeting)
    </div>
    <div role="tabpanel" id="tabpanel-tests" aria-labelledby="tab-tests" hidden>
      assert greeting
    </div>
    <div role="tabpanel" id="tabpanel-readme" aria-labelledby="tab-readme" hidden>
      How to say hello
    </div>
  </div>
)
