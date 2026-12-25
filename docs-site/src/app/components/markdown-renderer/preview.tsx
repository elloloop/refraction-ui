import { MarkdownRenderer } from '@refraction-ui/react-markdown-renderer'

const content = `### Release notes

Themes now follow the **system**. See [the guide](/components/markdown-renderer).

- Faster \`build\`
- Fewer surprises`

/** What the components page shows for MarkdownRenderer. */
export default function Preview() {
  return (
    <div className="w-full max-w-80">
      <MarkdownRenderer size="sm" content={content} />
    </div>
  )
}
