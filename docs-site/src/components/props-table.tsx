import { Fragment } from 'react'

interface PropDefinition {
  name: string
  type: string
  default?: string
  description: string
}

interface PropsTableProps {
  props: PropDefinition[]
}

/** Text in `backticks` is code. */
function Prose({ text }: { text: string }) {
  return text.split(/`([^`]+)`/).map((part, i) =>
    i % 2 ? (
      <code key={i} className="rounded-[4px] bg-muted px-1 py-0.5 text-[0.8125em] text-foreground">
        {part}
      </code>
    ) : (
      part
    ),
  )
}

/** A long type goes on to the next line between its parts, and only then within a name. */
function Type({ text }: { text: string }) {
  return text.split(/(?<=[<(|,.])/).map((part, i) => (
    <Fragment key={i}>
      {i > 0 && <wbr />}
      {part}
    </Fragment>
  ))
}

/** A name stays whole. Only a row for more than one, `a / b`, goes on to the next line, between them. */
function Name({ text }: { text: string }) {
  return text.split(' / ').map((name, i) => (
    <Fragment key={name}>
      {i > 0 && ' / '}
      <span className="whitespace-nowrap">{name}</span>
    </Fragment>
  ))
}

const head = 'px-4 py-2.5 text-left text-xs font-medium text-muted-foreground'

/**
 * On a phone each prop is a block of its own, as three columns do not fit. What
 * is still too wide for its place scrolls.
 */
export function PropsTable({ props }: PropsTableProps) {
  return (
    <div className="overflow-x-auto rounded-[var(--card-radius,var(--radius))] border border-border bg-card">
      <table className="w-full text-sm max-md:block">
        <thead className="border-b border-border max-md:sr-only">
          <tr>
            <th scope="col" className={`${head} w-[22%]`}>
              Prop
            </th>
            <th scope="col" className={`${head} w-[30%]`}>
              Type
            </th>
            <th scope="col" className={head}>
              What it does
            </th>
          </tr>
        </thead>
        <tbody className="divide-y divide-border max-md:block">
          {props.map((prop) => (
            <tr key={prop.name} className="align-top max-md:block max-md:px-4 max-md:py-3.5">
              <th scope="row" className="px-4 py-3 text-left font-normal max-md:block max-md:p-0">
                <code className="text-[0.8125rem] font-medium text-primary-text">
                  <Name text={prop.name} />
                </code>
              </th>
              <td className="px-4 py-3 max-md:block max-md:px-0 max-md:pb-0 max-md:pt-1">
                <code className="text-[0.8125rem] leading-relaxed text-foreground [overflow-wrap:anywhere]">
                  <Type text={prop.type} />
                </code>
                {prop.default && (
                  <span className="mt-1 block text-xs text-muted-foreground">
                    Default <code className="text-foreground [overflow-wrap:anywhere]">{prop.default}</code>
                  </span>
                )}
              </td>
              <td className="px-4 py-3 leading-relaxed text-muted-foreground md:min-w-56 max-md:block max-md:px-0 max-md:pb-0 max-md:pt-1.5">
                <Prose text={prop.description} />
              </td>
            </tr>
          ))}
        </tbody>
      </table>
    </div>
  )
}
