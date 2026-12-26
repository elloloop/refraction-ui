import { CommandInput } from '@refraction-ui/react-command-input'
import { astroOnly } from '../to-astro'

const StandaloneCommandInput = astroOnly('StandaloneCommandInput')

export default {
  react: <CommandInput aria-label="Comment" placeholder="Write a comment" value="Could you check this, @a" />,
  astro: (
    <StandaloneCommandInput aria-label="Comment" placeholder="Write a comment">
      Could you check this, @a
    </StandaloneCommandInput>
  ),
}
