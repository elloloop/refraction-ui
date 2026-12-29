import { SearchBar, SearchResultItem, SearchResults } from '@refraction-ui/react-search-bar'
import type { Examples } from '../main'

const column = 'flex w-80 max-w-full flex-col gap-4'

const examples: Examples = {
  states: () => (
    <div className={column}>
      <SearchBar placeholder="Search guides" />
      <SearchBar placeholder="Filled" defaultValue="Refunds" />
      <SearchBar placeholder="Long" defaultValue="A search that is much longer than the room there is for it in this bar" />
      <SearchBar placeholder="Loading" loading defaultValue="Refunds" />
      <SearchBar placeholder="Read-only" readOnly defaultValue="Read-only value" />
      <SearchBar placeholder="Disabled" disabled defaultValue="Disabled value" />
      <SearchBar placeholder="Disabled and empty" disabled />
    </div>
  ),
  sizes: () => (
    <div className={column}>
      <SearchBar size="sm" placeholder="Small" defaultValue="Small" />
      <SearchBar placeholder="Default" defaultValue="Default" />
      <SearchBar size="lg" placeholder="Large" defaultValue="Large" />
    </div>
  ),
  results: () => (
    <div className={column}>
      <SearchBar placeholder="Search help">
        <SearchResults>
          <SearchResultItem>Refunds</SearchResultItem>
          <SearchResultItem>Delivery times</SearchResultItem>
          <SearchResultItem>Returns by post, and what to do when the parcel comes back</SearchResultItem>
        </SearchResults>
      </SearchBar>
      <p className="mt-48 text-sm">Below the bar</p>
    </div>
  ),
  recent: () => (
    <div className={column}>
      <SearchBar placeholder="Search orders" recentSearches={['Refunds', 'Opening hours', 'A very long earlier search about parcels sent abroad in winter']} />
    </div>
  ),
  searching: () => (
    <div className={column}>
      <SearchBar placeholder="Search parcels" debounceMs={60000} onSearch={() => {}} />
    </div>
  ),
  rtl: () => (
    <div className={column} dir="rtl">
      <SearchBar placeholder="Search guides" />
      <SearchBar placeholder="Filled" defaultValue="Refunds" />
    </div>
  ),
}
export default examples
