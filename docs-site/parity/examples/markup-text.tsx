import { MarkupText } from '@refraction-ui/react-markup-text'
import type { Examples } from '../main'
import { Mail } from '../icons'

const message = 'Ask @Grace Hopper about **the plan** at https://example.com/plan and run `npm test` first.'
const mentions = [{ id: 'grace', start: 4, end: 17, type: 'user' }]
const long =
  'The long one: https://example.com/a/very/long/path/that/goes/on/and/on/without/any/space/to/break and `a.very.long.identifier.that.does.not.break.anywhere_at_all_in_the_line` too.'

const examples: Examples = {
  marks: () => (
    <div className="flex flex-col gap-4">
      <p>
        <MarkupText text="Press **Save** to keep it, or run `git status` to **see `what` changed**." />
      </p>
      <p>
        <MarkupText
          text="Write to us at {mail} any time."
          inline={{ mail: <span className="inline-block size-4 align-middle"><Mail /></span> }}
        />
      </p>
      <p>
        <MarkupText text={'Two lines of text,\nthe second one here. An unclosed **mark stays.'} />
      </p>
    </div>
  ),
  message: () => (
    <p>
      <MarkupText mode="message" text={message} mentions={mentions} onMentionClick={() => {}} onLinkClick={() => {}} />
    </p>
  ),
  static: () => (
    <p>
      <MarkupText mode="message" text={message} mentions={mentions} />
    </p>
  ),
  wrapping: () => (
    <p className="w-72">
      <MarkupText mode="message" text={long} onLinkClick={() => {}} />
    </p>
  ),
  sizes: () => (
    <div className="flex flex-col gap-4">
      {['text-xs', 'text-sm', 'text-2xl'].map((size) => (
        <p key={size} className={size}>
          <MarkupText mode="message" text={message} mentions={mentions} onLinkClick={() => {}} />
        </p>
      ))}
    </div>
  ),
  rtl: () => (
    <div dir="rtl">
      <p>
        <MarkupText mode="message" text={message} mentions={mentions} onLinkClick={() => {}} />
      </p>
    </div>
  ),
}
export default examples
