# @refraction-ui/astro-app-shell

App-style layout primitives.

## Composition

The header lives inside `AppShellMain`, **not** as a sibling of the sidebar:

```astro
<AppShell>
  <AppShellSidebar>...</AppShellSidebar>
  <AppShellMain>
    <AppShellHeader>...</AppShellHeader>
    <AppShellContent>...</AppShellContent>
  </AppShellMain>
  <AppShellOverlay />
</AppShell>
```

`<AppShell>` is a flex-row with sidebar + main as siblings. Putting the header at the top level collapses it into a thin column.

For a header that reaches over the sidebar, put what stands below it in an `AppShellBody`:

```astro
<AppShell>
  <AppShellHeader>...</AppShellHeader>
  <AppShellBody>
    <AppShellSidebar>...</AppShellSidebar>
    <AppShellMain>
      <AppShellContent>...</AppShellContent>
    </AppShellMain>
  </AppShellBody>
  <AppShellOverlay />
</AppShell>
```

## A second sidebar

`AppShellRightSidebar` stands across from the sidebar. On a phone it is a drawer too, which a button with `data-rfr-shell-toggle="right"` opens. In `AppShellMain` it goes in an `AppShellBody` beside the content:

```astro
<AppShellMain>
  <AppShellHeader>
    <button type="button" data-rfr-shell-toggle="right">Details</button>
  </AppShellHeader>
  <AppShellBody>
    <AppShellContent>...</AppShellContent>
    <AppShellRightSidebar>...</AppShellRightSidebar>
  </AppShellBody>
</AppShellMain>
```
