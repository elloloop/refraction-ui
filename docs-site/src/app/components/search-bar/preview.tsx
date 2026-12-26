import { SearchBar, SearchResultItem, SearchResults } from '@refraction-ui/react-search-bar'

/** What the components page shows for SearchBar. */
export default function Preview() {
  return (
    <div className="h-28 w-60">
      <SearchBar aria-label="Search guides" defaultValue="pay">
        <SearchResults aria-label="Results">
          <SearchResultItem>Take a payment</SearchResultItem>
          <SearchResultItem>Payouts</SearchResultItem>
        </SearchResults>
      </SearchBar>
    </div>
  )
}
