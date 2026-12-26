import { SearchBar } from '@refraction-ui/react-search-bar'

/** Filters what the page shows, so it has no list and nothing to wait for. */
export const filter = (
  <div className="w-60">
    <SearchBar aria-label="Filter members" placeholder="Filter members" />
  </div>
)

/** Empty, with what was searched for before. */
export const recent = (
  <div className="h-40 w-60">
    <SearchBar aria-label="Search guides" placeholder="Search guides" recentSearches={['refund', 'invite a teammate']} />
  </div>
)
