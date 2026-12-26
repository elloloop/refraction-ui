/**
 * Drawn portraits, so that the examples load nothing from elsewhere and show
 * nobody's photo.
 */
function portrait(look: {
  backdrop: [string, string]
  skin: string
  hair: string
  top: string
  /** Hair that falls behind the shoulders. */
  long?: boolean
  bun?: boolean
}) {
  const [light, deep] = look.backdrop
  const svg = [
    '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 96 96">',
    `<linearGradient id="b" x2="0" y2="1"><stop stop-color="${light}"/><stop offset="1" stop-color="${deep}"/></linearGradient>`,
    '<path fill="url(#b)" d="M0 0h96v96H0z"/>',
    look.long ? `<path fill="${look.hair}" d="M28 46c-3-39 43-39 40 0l5 32c-9 7-41 7-50 0z"/>` : '',
    look.bun ? `<circle cx="48" cy="15" r="8" fill="${look.hair}"/>` : '',
    `<path fill="${look.top}" d="M10 100c0-20 17-28 38-28s38 8 38 28z"/>`,
    `<path fill="${look.skin}" d="M41 56h14v16c0 8-14 8-14 0z"/>`,
    `<path fill="#000" fill-opacity=".12" d="M41 60c4 4 10 4 14 0v5c-4 4-10 4-14 0z"/>`,
    `<ellipse cx="48" cy="44" rx="16" ry="20" fill="${look.skin}"/>`,
    `<path fill="${look.hair}" d="M31 46c-4-32 38-32 34 0-2-9-5-14-10-16-6 4-15 5-20 4-3 3-4 7-4 12z"/>`,
    '</svg>',
  ].join('')
  return `data:image/svg+xml,${encodeURIComponent(svg)}`
}

export const portraits = {
  ada: portrait({ backdrop: ['#dfe4ff', '#a9b5f5'], skin: '#f1c7a5', hair: '#4b2d20', top: '#3b3f8f', long: true }),
  alan: portrait({ backdrop: ['#d5f3e6', '#8fd5b7'], skin: '#e5b48c', hair: '#33302e', top: '#1f5f4c' }),
  katherine: portrait({ backdrop: ['#ffe9c2', '#f6bd6b'], skin: '#8a5a3c', hair: '#1f1512', top: '#8a3b1c', bun: true }),
  barbara: portrait({ backdrop: ['#fbdce6', '#ee9fb8'], skin: '#f4d0b5', hair: '#b9772f', top: '#7d2347', long: true }),
  grace: portrait({ backdrop: ['#d3ecfb', '#83bfe6'], skin: '#d9a27c', hair: '#23262f', top: '#17506f', bun: true }),
  edsger: portrait({ backdrop: ['#ffdfd2', '#f29b7d'], skin: '#efc3a0', hair: '#8c8a88', top: '#7c2f1c' }),
  margaret: portrait({ backdrop: ['#ecdcfb', '#bd94e6'], skin: '#6f4530', hair: '#1a1210', top: '#4c2275', long: true }),
}
