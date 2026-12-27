---
id: product-structure
title: Product structure
kind: rule
summary: How to get from people and their tasks to the areas and screens of a product, before the first screen is written.
synonyms: [information architecture, IA, site map, screen map, app structure, sections, menu structure, main menu, what goes where, top level, user flows]
components: [app-shell, nav-item, tabs, popover, dropdown-menu, command-dialog]
related: [navigation, page-tab-dialog, app-frame, data-list, record, form-page, settings, words]
---

## The rule

People, their tasks, the things they work on, areas, screens: in that order. Write the screen map below before any screen.

- 3 to 7 areas, each named with a word its users say. Fewer only when the product holds no more than that.
- Every object has one home: one list, one page of its own, one address.
- Every screen serves a task on the list and has at most one main action.
- A daily task is at most 2 steps from the start screen, a weekly one 3, a rare one 4.

## How to decide

**1. People.** List each kind of person by what they come to do. Two kinds with the same tasks are one, whatever their role.

**2. Tasks.** Write up to 10 for each person as verb and object, in their words: "Take in a bike". Take them from the
request, support messages and what people do today; put `?` after a guess and ask about it. Give each a frequency: `daily`,
`weekly` or `rarely`. A task ends in a result the person could tell somebody about. "View the dashboard", "Manage users"
and "Use the assistant" are not tasks: write what the person finds out or gets done.

**3. Objects.** Take the nouns out of the tasks. A noun is an object when there are many of it, each has a name or number,
and people say "open that one". If it only exists inside another (a comment, a line, a photo, a status), it is a part of
that one. Two words for one thing: keep the users' word and use it everywhere. Do not copy database tables, services or teams.

**4. Areas.** An object, or a few that are used together, is an area when a person opens it on its own, at least one daily or
weekly task starts there, and it holds more than one thing. If one of the three fails, see step 5.

- More than 7: join two that the same person uses in one sitting, until there are 7. Fewer than 3: keep them, invent none.
- Two kinds of people who share no object, or need different lists of it (what I bought, what I sold): a set of areas for
  each, and a switch in the account menu for somebody who is both.
- Name: a word from the task list, a plural for objects (Repairs), up to 2 words and 14 characters. Order: by number of
  daily tasks, then weekly ones. The first area is the start screen.
- Home or Today is an area only when one person's daily tasks start in two or more areas. It lists what waits for that
  person, and each row opens the thing in its home.

**5. What is not an area.**

| Candidate | Where it goes |
| --- | --- |
| Dashboard, Overview | Its numbers go to the top of the area they count. Home only by the rule above |
| Reports, Analytics | The area whose objects they count. An area only when comparing areas is a daily or weekly task |
| Notifications | A bell in the top bar that opens a `popover`. An area only when working through them is a daily task |
| Search | A field or button in the top bar that opens `command-dialog` |
| New, Upload, Import, Export | A button on the list it adds to or takes from |
| Assistant, AI | A button on the object it helps with. An area only when people come back to past conversations |
| Drafts, Archive, Trash, Favourites | A filter on the object's list |
| Members, Billing, Integrations, API keys, Audit log | Workspace settings |
| Profile, password, theme, sign out, Help | The account menu on the avatar |
| A team, supplier, service or technology | The object the person gets from it |
| More, Other, Tools, Resources, Management | Nowhere. Give each thing in it a home |

**6. Homes.** Give every object one area. Anywhere else it is a row, a link or a short summary that opens the home, and it
is edited only there. A customer's page may list their repairs; a press on one opens `/repairs/:id`.

**7. Screens.** Start with two for each object, its list and its own page, and a third to create it when that takes more than
4 fields. Tasks on the same object share a screen. Split a screen that needs two main actions. Drop a screen without a task.
`page-tab-dialog` decides what opens over a screen instead. Sign-in, first run, error and public pages are not in the map.

**8. Settings.** Ask whose screen changes when it is changed.

| Who notices | Where |
| --- | --- |
| Only the person who changes it | Your account, in the account menu |
| Everybody in the workspace | Workspace settings: foot of the rail, or the account menu when there is no rail. Shown only to those who may change them |
| Everybody who uses one object | On that object, as its last tab or in its menu |
| Only this person, during a daily task | Not a setting: a filter, sort or view on that screen |
| Every customer (staff who run the product) | A separate app or entrance, never an area next to the customers' ones |

**9. Depth.** Three levels at most: area, object, part of the object. For a fourth, give the thing its own home and link to
it, or show it in a tab or sheet. Folders that people make themselves are content and may go deeper.

**Adding to a product that exists.** Write the map from the routes in the code, then add the new tasks. Find the home of
their object first: a new feature is an action, a tab or a filter there unless it passes step 4.

## Examples

The map always has these blocks and columns, in this order. Save it as `screen-map.md` next to the product's README, show it
to whoever asked for the product, and update it together with the screens. A step is one press that opens something: a
screen, menu, sheet or dialog. Typing, scrolling and saving are not steps.

```
PEOPLE   who | comes to
Front desk | take bikes in and hand them back
Mechanic | repair what is booked
Owner | see what comes in, set the opening hours
TASKS   id | who | task | how often | path from the start screen | steps
T1 | Front desk | Take in a bike | daily | New repair | 1
T2 | Front desk | Hand a bike back and take payment | daily | Repair 1042 > Take payment | 2
T3 | Mechanic | See what to repair next | daily | - | 0
T4 | Mechanic | Note work and parts on a repair | daily | Repair 1042 | 1
T5 | Front desk | Find what a customer had done before | weekly | Customers > Dana Whitlock | 2
T6 | Owner | See what came in this week | weekly | Sales | 1
T7 | Front desk | Refund a sale | rarely | Sales > Sale 388 > Refund | 3
T8 | Owner | Change the opening hours | rarely | Shop settings | 1
OBJECTS   object | home | its parts | also shown in
Repair | Repairs | work done, parts used, photos | Customers
Customer | Customers | contact details, bikes | Repairs
Sale | Sales | items, payment, refund | Repairs
AREAS   place | name | address | who sees it
1 | Repairs | /repairs | everyone
2 | Customers | /customers | everyone
3 | Sales | /sales | Front desk, Owner
foot | Shop settings | /settings | Owner
SCREENS   address | title | tasks | main action | guide
/repairs | Repairs | T1 T3 | New repair | data-list
/repairs/new | New repair | T1 | Save repair | form-page
/repairs/:id | Repair 1042 | T2 T4 | Take payment | record
/customers | Customers | T5 | none | data-list
/customers/:id | Dana Whitlock | T5 | none | record
/sales | Sales | T6 T7 | none | data-list
/sales/:id | Sale 388 | T7 | Refund | record
/settings | Shop settings | T8 | Save | settings
OVER A SCREEN   address | what | tasks | place
/repairs/:id | Take payment | T2 | sheet
/sales/:id | Refund | T7 | dialog
```

Wrong, for the same shop: Dashboard, Repairs, Bikes, Customers, Booking Service, Payments, Reports, Notifications, AI
Assistant, Integrations, Settings. A bike is a part of its customer, Booking Service is a system's name for Repairs,
Payments and Reports both show sales, and steps 5 and 8 place the rest.

## Check

1. `refraction map screen-map.md` has no errors; judge its warnings. It covers 2 to 6, except team and technology names in 3.
2. At most 7 numbered areas. One that is in the left column of step 5 meets the condition given there.
3. No area name holds a team, a technology, or one of: management, system, module, hub, center, service, tools, misc.
4. Every task is in SCREENS, and every screen has a task. No daily task takes more than 2 steps, weekly 3, rare 4.
5. Every object is in OBJECTS once, and exactly one address ends in its `:id`.
6. No address has more than 3 parts after the workspace's own. No two screens share a title or have two main actions.
7. The code's router and SCREENS list the same addresses, apart from the pages step 7 leaves out.
8. Give one person of each kind, or a fresh agent if there is nobody, only the area names and the tasks. They pick the right
   area at once for every daily task and 8 of 10 of all tasks. If not, rename or move what they missed and ask somebody new.
