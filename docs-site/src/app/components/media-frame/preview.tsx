import { MediaFrame } from '@refraction-ui/react-media-frame'
import { Scenery } from '../scenery'

/** What the components page shows for MediaFrame: one height, three shapes. */
export default function Preview() {
  return (
    <div className="flex w-full items-end justify-center gap-3 [&>*]:shadow-lg">
      <MediaFrame aspectRatio="16:9" label="16:9" className="w-48 @md:w-[17.5rem]">
        <Scenery scene="dawn" className="absolute inset-0 size-full" />
      </MediaFrame>
      <MediaFrame aspectRatio="1:1" label="1:1" className="hidden w-[9.85rem] @md:block">
        <Scenery scene="sea" className="absolute inset-0 size-full" />
      </MediaFrame>
      <MediaFrame aspectRatio="9:16" label="0:09" labelAlignment="bottom-end" className="w-[3.8rem] @md:w-[5.55rem]">
        <Scenery scene="dunes" className="absolute inset-0 size-full" />
      </MediaFrame>
    </div>
  )
}
