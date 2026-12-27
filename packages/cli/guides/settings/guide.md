---
id: settings
title: Settings
kind: layout
summary: Pages where people change their own profile, preferences and notifications, and where admins change a workspace, its members and its permissions.
synonyms: [preferences, account settings, workspace settings, admin settings, profile page, team members, roles and permissions, notification settings, danger zone, delete account]
components: [page-header, list-item, card, switch, native-select, input, field, button, dialog, dropdown-menu, icon-button, avatar, badge, callout, empty-state, skeleton]
related: [product-structure, navigation, forms, actions, states, words, small-screens, data-list, form-page, plans-and-billing, page-tab-dialog]
---

## Use it when

- A choice stays until somebody changes it again: a language, an email they get, who may invite people.
- There are 5 or more of these choices, or the product has members with roles.
- Something belongs to the account or the workspace and to no single object: its name, its address, its deletion.

## Use something else when

- The choice belongs to one object, such as who can see one project: that object's page, `record`.
- People change it during daily work, such as a sort order or a filter: on that screen, `data-list`.
- One button saves one object with 5 to 15 fields: `form-page`.
- It is about a plan, a payment method or invoices: a section here that follows `plans-and-billing`.
- Somebody has just signed up and has to choose before they can start: `first-run`.

## Arrangement

Settings take the place of the product's sidebar, so there are never two. From 768 px there are two columns; each scrolls on its own.

1. **Navigation, 256 px.** A link back with the workspace's name, the `h1` "Settings", then the sections as links in two groups:
   - "Personal · Only for you": Profile, Preferences, Notifications.
   - "Workspace · For everybody in it": General, Members, Permissions, then Billing if there is one.
2. **Section, at most 720 px wide, in the middle of what is left.** The group's name in small letters, the section's title as `h2`, and one sentence that says what is in it. Where changes are saved at once, that sentence says so.
3. **Groups of rows, 32 px apart.** A 16 px title as `h3`, then one card with 1 to 6 rows and a line between them.
4. **Rows, 16 px padding.** At the start the label, and under it one muted sentence. At the end the control: 256 px for a field or a select, its own width for a switch or a button.
5. **What cannot be undone.** The last group, 48 px below the others, with a red border and a title that says what is in it: "Transfer or delete", not "Danger zone".

Personal comes first: everybody has it, and only some people have the rest. Give each section its own address, such as `/settings/members`, so that Back works and a colleague can be sent there. Split a section with more than 12 rows. Add a search field above the navigation from 40 settings on.

Write the row for somebody who has never opened the page:

- The label names the setting, or says what is true when the switch is on: "Projects can be shared by link".
- The sentence says what follows from it: "Anybody with the link can read the project without signing in." Leave it out when it would repeat the label.
- Options are the real values: "Lisbon (GMT+0)", "20:00 to 08:00". Show the current one, also when it is the default.

**Members** is one card with a row for each person, you first: avatar, name with "You" or "Invited", email address, role as a select of 128 px, and a menu. From 10 people add a search field, from 50 use `data-list`. **Permissions** asks "Who can" and has one row for each thing people may do, with a select of roles. Use a table of roles and permissions only when people can make their own roles.

## Actions

What saves, and when. Never mix the two kinds in one group:

| Setting | Saved | Feedback |
| --- | --- | --- |
| A switch or a select | At once, no button | The control itself. If it fails, put it back and write why in the row |
| A text, such as a name or an address | "Save changes" at the foot of its card | "Saved" beside the button until the next change |
| A switch that signs people out or stops their work | After a dialog that names them | The control, once it is confirmed |

- **Main action:** the section's own. "Save changes" in Profile and General, "Invite people" in the header of Members. Preferences, Notifications and Permissions have none.
- **Save changes** stays enabled. Pressing it checks the texts, writes what is wrong in the row and moves the focus there.
- **Leaving with unsaved text** asks "Leave without saving?", with "Keep editing" and "Discard changes". Ask on every link out of the section, and with the browser's own warning when the tab closes.
- **Inviting** opens a dialog with one field for several addresses and one select for the role. The people are in the list at once, marked "Invited", and their menu has "Send invitation again" and "Cancel invitation".
- **A role** changes at once. Nobody changes their own role, and "Owner" is not in the select: ownership moves only by a transfer.
- **Removing a person** is the last item in the row's menu. The dialog says what happens to their work: "Their tasks and files stay."
- **Transfer and delete** are outlined buttons that open a dialog. Only the button inside the dialog is red. To delete a workspace, people type its name; the text counts what is lost: "14 projects and 1,208 files are deleted for all 6 people."
- **An owner who deletes their account** has to transfer or delete the workspace first. Disable the button and say so in its row.

## States

- **Loading:** the navigation, the title and its sentence are real. Grey rows stand for one group: a grey label, a grey sentence and a grey control. Never show a switch as off before its value is known.
- **Saving:** a switch moves at once. A button shows its spinner, and a dialog stays open until the answer is there.
- **Error, loading:** in the place of the groups. "Your settings did not load", then "Nothing was changed", then "Try again". The navigation keeps working.
- **Error, saving:** the old value is back and the row says "Not saved: you are offline. Try again when you are back." Typed text stays in its field.
- **Empty:** only Members can be. Your own row stays, and under it "Nobody else is here yet" with "Invite people". The header has no button in this state.
- **No results:** only with a search field. Repeat what was typed and offer "Clear search".
- **No permission:** leave out sections and groups that a role may not change. A link to one says who can change it: "Only the owner and admins can change this. Ask Ines Moreau."
- **After deleting:** a page that says what is gone and has one button, "Go to your workspaces".

## Small screens

Under 768 px settings are a list of sections, and each opens as its own screen.

- A row in the list is at least 56 px high: icon, title, what is set now ("Two-step sign-in not needed", "6 people") and an arrow. No row is marked as chosen.
- A section starts with "‹ Settings", which stays at the top while the section scrolls. The phone's own Back does the same: it goes to the list, not out of the settings.
- Back puts the focus on the row people came from, at the same scroll position.
- A switch stays at the end of its row, and a press anywhere in the row changes it. A field, a select or a button goes under its label; fields and selects are as wide as the card.
- Buttons, fields and selects are 44 px high.
- In Members the role goes under the name, and the menu stays at the end of the first line.

## Mistakes

- One "Save" at the foot of a page of switches, and people leave without pressing it → each switch is saved at once.
- A green "Saved" message after every switch → the switch has moved, and that is enough. Say something only when it fails.
- "Disable email notifications" as a switch, so that on means off → "Email me when somebody mentions me".
- "Settings saved" while the server refused → put the old value back and say why in that row.
- "Enable SSO enforcement" → "Everybody has to sign in with the company account", and a sentence about who that signs out.
- My language and the workspace's name in one list → two groups that say who notices a change.
- A member sees 12 disabled workspace settings → the Workspace group is not there.
- "Are you sure?" with "Yes" and "No" → "Remove Priya Raman?" with "Cancel" and "Remove person".
- A red "Delete workspace" button beside "Save changes" → its own group at the end, outlined, with the red button in the dialog.
- Tabs across the top of a phone with six sections, half of them out of sight → a list of sections that open.
