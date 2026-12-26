import { ContentProtection } from '@refraction-ui/react-content-protection'

export const locked = (
  <ContentProtection isLocked watermarkText="Draft" overlay={<button type="button">Subscribe to read on</button>} className="p-4">
    <p>The price is firm until the end of March.</p>
    <a href="#terms">Terms</a>
  </ContentProtection>
)

export const lockedInItsOwnWay = (
  <ContentProtection
    isLocked
    blurSigma={8}
    absorbPointersWhenLocked={false}
    watermarkText="Sample"
    watermarkOpacity={0.2}
    watermarkAngle={30}
  >
    <p>The price is firm until the end of March.</p>
  </ContentProtection>
)
