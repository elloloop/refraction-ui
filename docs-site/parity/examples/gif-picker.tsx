import * as React from 'react'
import { GifPicker, type GifPickerItem } from '@refraction-ui/react-gif-picker'
import type { Examples } from '../main'

const pictures = [
  'iVBORw0KGgoAAAANSUhEUgAAAMgAAACWCAIAAAAUvlBOAAACJUlEQVR42u3dQXEDQRRDwSFhNGEXfMaTQ07mkFo7K6mrHgL9Ps+cr+8f6fKOCQSWwBJYElgCS2BJYAksgSWBJbAElgSWwBJYElgCS2BJYAksgSWBJbAElgTWlf0+H3/LdGBdhgkysN6OCbJ1WB8jtczrIIUXWMGk1ngdpPACq4TUAq9DFVtgFapqtXWQwgusZlVltg5VbIHVr6rG1qGKLbBWVBXYOlSxBdaWqmhbhyq2wAILLKq2bR2q2AJrV1WcLbDAmoc1rirLFlhgbcNCKssWWGANw4IpzhZYYK3CwijRFlhgTcICKNQWWGCBJbDAAosqtsASWGCBBRZYM7CgibYFFlhgCSywwAILLLAEFlhggQUWWAILLLDAAgssgQUWWGCBBZbAAgsssMACS2CBBRZbVIEFFlhggQUWWN5uoAossMACCyywwAKLLW+QggWWd96pAgsssNiiCiywwGKrWxVYYIHFlj+hwQIrDNayrawz5cHatBV3o0hYa7YSDwQWWGBN2gq9TjCsBVu5p8mG1W0r+i7xsFptpR+lAVafrYKLlMBqstVxjh5YHbZqblEFK91W0yHaYIXy6jtBJ6wsW5X718JKsdU6fjOsm/Pqnr0f1g15LQy+AusmvHam3oL1j7zWRl6E9WFem/PuwnorMpOCdRky04ElsASWBJbAElgSWAJLYElgCSyBJYElsASWwLKCwBJYAksCS2AJLAksgSWwpMt6AYjT8x64jbotAAAAAElFTkSuQmCC',
  'iVBORw0KGgoAAAANSUhEUgAAAMgAAADICAIAAAAiOjnJAAACuUlEQVR42u3cUXUdQRBDwUZj/oDCJeGQPDsjqXQugun63b1fX1/SxztPILAElsCSwBJYAksCS2AJLAksgSWwJLAElsCSwBJYAksCS2AJLAksgSWwJLAElsCSwBJYAksCS2AJLAmsf+r3J+YZwfqMJM7A+jlPhB1PhIEV7GlN2CGFF1hVpLp5HVJ4gVVLqo/XUcUWWP2kangdVWyBNUQqnddRxRZYo6oSbR1SeE3DQirL1lHF1igsjBJtHVVszcFCJ9fWUcXWECxc0m2BBdYMLFAKbB1VbPXDgqPGFlhgtcPCosnWUcUWWAYWVdu2jiq2wDKwqNq2BRZYdbAcvtgWWGB1wXLybltggVUEy7HrbYEFFlgGFlXjtsACCywDi6pxW2CBBZaBRdW4LbDAAsvAAgsssMBKhuWoU7bAAgssAwsssMACCywDCyywwAILLAMLLLDAAgssAwsssMACCywDCyywwAILLAMLLLDAAgssA8tFwQILLN8V2nuqwAILLAMLLLDAAssf/SxEFVhggWVgsTWuCiywwDKw2BpXBRZYYBlYbI2rAgusOlhsFasCC6xGWGy1qgILrFJYbFWqAgusXlhs9al6BRZbZarAAqsdFltNqt6CxVaNKrDA2oDFVoeqF2GxVaDqUVhspasCC6wxWGxFq3oaFlu5ql6HxVaoqgBYbCWqyoDFVpyqGFhsZalKgsVWkKowWOO8ss6UB2vTVtyNImGt2Uo8UCqsEV65p8mG1W0r+i7xsCp5FVykBFaTrY5z9MAq4NV0iDZYobz6TtAJK4hX6+M3w3qcV/ez98N6TdjIaw/B+r/C1h55EdZPCpt922lY3+HMM4IlsASWBJbAElgSWAJLYAksryCwBJbAksASWAJLAktgCSwJLIElsCSwBJbAksASWAJLAktgCSwJLIElsKS/7w9H44xUKLcUHQAAAABJRU5ErkJggg==',
  'iVBORw0KGgoAAAANSUhEUgAAAJYAAADICAIAAACF548yAAACEklEQVR42u3dwXECQRAEwfaA38kHmSI35Sg2oBA300tGlAN0fo+dXL8/qi4mQCiEQojQCgiFUAgRCqEQCiFCIRRCIUQohEIohAiFUAiFEKEQCqEQIhRCIRRChEIohEKIUAiFUAgRCqEQCiFCIRRCIUQohEL4So+v77+FsJLtMM58ONsBnIHXDhl47ZCB1w4ZeO2QgdcOGX7tiuHXrhh47ZDh164Yfu2K4deuGH7tiuHXrhh+7Yrh164Yfu2KCBHym1YMv3bF8GtXRIiQ37QiQoT8phURIuQ3rYgQIb9pRYQI+U0rIkSIECHCdYSQblZEiBAhQoS7CPHcr4gQIUKECBEiRIgQIUKECBEiRIgQIUKECBEiRIgQIUKECBEiPISQos+fECJEiBAhRX+LQYgQIUKEFD2XgNC7M96dQYiQ4m1+CBFSnPZDiJDitB9ChBSn/VyLqfdzs6neDyFCitN+rojW+7nlW+93uajd7ne5a9/uN0x4kuLghsOEZyjODjhP2K44vt4KwlLIJbstIuxS3DPaLsIWxVWLrSNcDrlwq6WECyHXrrSacAnk8n0KCAchK5apIbwZsmiTMsK3cpbuUEz4L5wH/PZDCD85hAiFUAgRWgGhEAohQiEUQiFEKIRCKIQIhVAIhRChEAqhECIUQiEUQoRCKIRCiFAIhVAIEQqhEAohQiEUQiFEKIRCKIQIVdMT7Jc13YAl//sAAAAASUVORK5CYII=',
  'iVBORw0KGgoAAAANSUhEUgAAAMgAAABkCAIAAABM5OhcAAABaElEQVR42u3dwQ3DMAwEQfaUb6p0unQL+bgGA5IA8gbYCg7ztMX6fW5peWUCgSWwBJYElsASWBJYAktgSWAJLIElgSWwBJYElsBq1f/6vs1oYK30RBhY20nhBdZGUnilw9pKCq+iii2w+pGK5VVUsQVWb1VRtooqtsCaoCrEVlHFFlhzVI23BRZYYM1SNdtWUcUWWGCBRVW2LbDAAmuoqpG2wAILrLmq5tkCCyywwAKLqnBbYIEFFlhggQUWWGCBBRZYYIEFFlhggQUWWGCBBRZYYIEFFlhggQUWWGCBBRZYYIHlC1KwwAILLLDA8l8hWGCBxRZVYIEFFlvexwILLLA625o6vleTqQILLLDYcpniZosqsCbYShjcvUKqwOpvK2dqN6GpAqstr8CFQ2GdtJU5by6sA7ySh02HtYmXScFazMuMYK0UZjSwBJbAksASWAJLAktgCSwJLIElsCSwBJbAksASWOrTA1ioKlG5COrgAAAAAElFTkSuQmCC',
  'iVBORw0KGgoAAAANSUhEUgAAAMgAAADICAIAAAAiOjnJAAACr0lEQVR42u3bUVEEQBBDwTWAWVQgAC0oQwAeuOPYJF31FEz6d87b54f09I4TCCyBJbAksASWwJLAElgCSwJLYAksCSyBJbAksASWwJLAElgCSwJLYAksCSyBJbAksASWwJLAElgCSwLrob7fvx7PGcF6jiTOwHqdJ8IOT4SBFexpTdhBCi+wqkh18zpI4QVWLak+XocqtsDqJ1XD61DFFlhDpNJ5HarYAmtUVaKtgxRe07CQyrJ1qGJrFBZGibYOVWzNwUIn19ahiq0hWLik2wILrBlYoBTYOlSx1Q8LjhpbYIHVDguLJluHKrbAElhUbds6VLEFlsCiatsWWGDVwTJ8sS2wwOqCZfJuW2CBVQTL2PW2wAILLIFF1bgtsMACS2BRNW4LLLDAElhUjdsCCyywBBZYYIEFVjIso07ZAgsssAQWWGCBBRZYAgsssMACCyyBBRZYYIEFlsACCyywwAJLYIEFFlhggSWwwAILLLDAElgWBQsssPwVysOqXcECCyywBJbAYosqsASWwGKLKrAElsBiiyqwBJbAYosqsDQOi61iVWCB1QiLrVZVYIFVCoutSlVggdULi60+VbfAYqtMFVhgtcNiq0nVXbDYqlEFFlgbsNjqUHUjLLYKVF0Ki610VWCBNQaLrWhVV8NiK1fV7bDYClUVAIutRFUZsNiKUxUDi60sVUmw2ApSFQZrnFfWTHmwNm3FbRQJa81W4kCpsEZ45U6TDavbVvQu8bAqeRUsUgKryVbHHD2wCng1DdEGK5RX3wSdsIJ4tR6/GdblvLrP3g/rNmEj1x6C9b/C1o68COuVwmZvOw3rL5w5I1gCS2BJYAksgSWBJbAElsByBYElsASWBJbAElgSWAJLYElgCSyBJYElsASWBJbAElgSWAJLYElgCSyBJf2+HwoSArjyIzXUAAAAAElFTkSuQmCC',
  'iVBORw0KGgoAAAANSUhEUgAAAMgAAACgCAIAAADGnbT+AAACN0lEQVR42u3dUVEEQBBDwTGFIyTgAhl4QwciOI5L0lVPwaS/d+/941N6eOcEAktgCSwJLIElsCSwBJbAksASWAJLAktgCSwJLIElsCSwBJbAksASWAJLAktgCazBvr7ffpMDgvUwTJCB9QxPhI3CepqncWGHFF5gZZOa4nVI4QVWlapuW4cUXmB1qqq0dUjhBVa5qiZbRxVbYE2o6rB1VLEF1pCqdFtHFVtgzanKtXVUsQXWqKpEW0cVW2CBBRZV27aOKrbAElhUbds6qtgCS2BRtW0LLLD2YKGTawsssMZgQRNtCyywwBJYVI3bAgsssAQWVeO2wAILLIEFFlhUsQWWwAILLLDAAktggQUWWGCBJbDAAgsssMASWGCBBRZYYAkssMACCyywBBZYYIEFFlgCCyyw2KIKLIEFFlhggeW1GarAAgsssMDyBilVYIEFFlhg+ZmCKrDAAostqsACCyy2WlWBBdYwLLbiVMXAYitLFVhgzcNiK0hVGCy2gpYCCyywtm1lzZQHa9NW3EaRsNZsJQ6UCmvHVug6wbAWbOVOkw2r21b0LvGwWm2lj9IAq89WwSIlsJpsdczRA6vDVs0WVbCieZWtUAgr0VbfBJ2wgni1Hr8Z1uvbKr58OayX5VV/8wlYL8Vr5NpDsP6d19Sd52A9X9jmeXdh/bWw8auC9UhkDgiWwBJYElgCS2BJYAksgSWBJbAElsByBYElsASWBJbAElgSWAJLYElgCSyBJYElsLTWD3DUmOeVhBsYAAAAAElFTkSuQmCC',
  'iVBORw0KGgoAAAANSUhEUgAAAKAAAADICAIAAADgCn1NAAACJElEQVR42u3dW1FFURBDwQhAA0JQgiakogIRwJ2ZnK5aCtK/+5HvzzcVFxMAFmABFmABFmABBizAAizAAizAAgxYgAVYgAVYgAVYgAELsAALsAALsAADFmABFmABFmABBizAAizAAizAAizAgAVYgF/e+8fXbwJciFqMHa7d0uHaLR203cxB280ctN3ModttHLTdzKHbbRy03cyh220cut3GodttHLrdxqHbbRy63cah220cut3GodttHLrdxoAB071sHLrdxoAB071sHLrdxoAB071sDBgw3cvGgAHTvWwMGDBgwHTXGgMGDBgw3bXGgAEDBgz4WcCo9hgDBgwYMGDAAizAgAEDBgwYMGDAgAVYgAEDBgwYMGDAgAEDBizAgJ2qpAsYMGDAgAEzdn1UgOWNDrqAAQMGzLhHFzBgxpd1AQNmfFkXMGDGl3X9m1SuCxgw48u6fh8t1wUMmPFl3THgZxqP7DwG/DTjqZEngZ9jPLjwMPATjGfnnQfuNh7fdgVwq/GGYbcA9xkvWXURcJPxnkl3AXcYr9pzHfBp5oVLLgW+aLxzxr3Ah5g3D7gdeL/x8vUOAK9lPrHbGeBVzIcWOwY8znxuq5PAr5e+O9Ft4P+WLlimBPgPscvWKAQWYMACLMACLMACLMCABViABViABViABRiwAAuwAAuwAAswYAEWYAEWYAEWYMACLMACLMACLMACDFiABViABViABRiw2voBVXyfcYwCj2cAAAAASUVORK5CYII=',
].map((data) => `data:image/png;base64,${data}`)

const gifs: GifPickerItem[] = [
  { id: 'g0', previewUrl: pictures[0], animatedUrl: pictures[0], width: 200, height: 150, alt: 'Waving hand' },
  { id: 'g1', previewUrl: pictures[1], animatedUrl: pictures[1], width: 200, height: 200, alt: 'Confetti' },
  { id: 'g2', previewUrl: pictures[2], animatedUrl: pictures[2], width: 150, height: 200, alt: 'Thumbs up' },
  { id: 'g3', previewUrl: pictures[3], animatedUrl: pictures[3], width: 200, height: 100, alt: 'Dancing' },
  { id: 'g4', previewUrl: pictures[4], animatedUrl: pictures[4], width: 200, height: 200, alt: 'Applause', badge: 'In review' },
  { id: 'g5', previewUrl: pictures[5], animatedUrl: pictures[5], width: 200, height: 160, alt: 'Party parrot', title: 'Party parrot' },
  { id: 'g6', previewUrl: pictures[6], animatedUrl: pictures[6], width: 160, height: 200, alt: 'High five' },
]
const nothing = () => {}
const attribution = 'Powered by Example GIFs'

const examples: Examples = {
  popular: () => <GifPicker results={gifs} attribution={attribution} onSelect={nothing} />,
  more: () => <GifPicker results={gifs.slice(0, 3)} hasMore onLoadMore={nothing} onSelect={nothing} />,
  'loading-more': () => <GifPicker results={gifs.slice(0, 3)} status="loading" hasMore onLoadMore={nothing} onSelect={nothing} />,
  loading: () => <GifPicker results={[]} status="loading" onSelect={nothing} />,
  error: () => <GifPicker results={[]} status="error" onRetry={nothing} onSelect={nothing} />,
  empty: () => <GifPicker results={[]} defaultTab="recent" onSelect={nothing} />,
  'no-matches': () => <GifPicker results={[]} defaultQuery="zebra" tabs={['popular']} onSelect={nothing} />,
  rtl: () => (
    <div dir="rtl">
      <GifPicker results={gifs.slice(0, 4)} attribution={attribution} onSelect={nothing} />
    </div>
  ),
}
export default examples
