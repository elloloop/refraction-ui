import { ContentProtection } from '@refraction-ui/react-content-protection'
import { Button } from '@refraction-ui/react-button'
import type { Examples } from '../main'

const lesson = (
  <div className="flex flex-col items-start gap-3 p-4">
    <p>Photosynthesis turns light, water and air into sugar.</p>
    <p>The first step catches light and splits water. The second builds sugar out of carbon dioxide, and the leaf gives off oxygen.</p>
    <Button variant="outline">Read more</Button>
  </div>
)

const examples: Examples = {
  watermark: () => (
    <ContentProtection watermarkText="Ada Lovelace">{lesson}</ContentProtection>
  ),
  strong: () => (
    <ContentProtection watermarkText="Ada Lovelace, confidential" watermarkOpacity={0.3} watermarkAngle={-20}>
      {lesson}
    </ContentProtection>
  ),
  locked: () => (
    <ContentProtection isLocked overlay={<Button>Subscribe</Button>}>
      {lesson}
    </ContentProtection>
  ),
  'locked-plain': () => (
    <ContentProtection isLocked blurSigma={8}>
      {lesson}
    </ContentProtection>
  ),
  unlocked: () => <ContentProtection>{lesson}</ContentProtection>,
  rtl: () => (
    <div dir="rtl">
      <ContentProtection watermarkText="Grace Hopper">{lesson}</ContentProtection>
    </div>
  ),
}
export default examples
