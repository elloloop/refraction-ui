import { CommandGroup, CommandList } from '@refraction-ui/react-command'
import { Face, Glyph } from '../cast'
import { PalettePanel, PaletteResult } from './palette-panel'

/** What the components page shows for CommandDialog: its panel in place, so nothing covers the page. */
export default function Preview() {
  return (
    <PalettePanel className="stage-lift w-full max-w-[30rem] rounded-[var(--card-radius,var(--radius))]" query="ad">
      <CommandList>
        <CommandGroup>
          <PaletteResult query="ad" label="Ada Lovelace" description="Engineering" icon={<Face who="ada" />} />
          <PaletteResult query="ad" label="Add a customer" description="Opens a new form" icon={<Glyph name="plus" />} />
          <PaletteResult query="ad" label="Roadmap 2027" description="Edited yesterday" icon={<Glyph name="file" />} />
        </CommandGroup>
      </CommandList>
    </PalettePanel>
  )
}
