import * as React from 'react'
import { RichEditor } from '@refraction-ui/react-rich-editor'

export default <RichEditor defaultValue="<p>Two loaves, <strong>sliced</strong>.</p>" showCount name="note" />

export const empty = <RichEditor aria-label="Note" placeholder="Write a note" maxLength={200} />

export const bare = <RichEditor showToolbar={false} />

export const readOnly = <RichEditor defaultValue="<p>Two loaves.</p>" readOnly />
