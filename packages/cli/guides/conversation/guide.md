---
id: conversation
title: Conversation
kind: layout
summary: Messages between people, or between a person and an assistant, with a list of conversations, the messages, a composer and replies in a side panel.
synonyms: [chat, messaging, inbox, direct messages, team chat, assistant chat, ai chat, chatbot, copilot, thread, support chat, message list]
components: [list-item, search-bar, badge, avatar, pane-header, message-row, separator, jump-to-latest, composer, thread-summary, reaction-bar, markdown-renderer, live-dot, icon-button, button, dialog, sheet, empty-state, skeleton]
related: [list-detail, workspace, search, first-run, states, actions, words, small-screens]
---

## Use it when

- People write to each other and read the answers in order: a team chat, direct messages, customer support.
- A person asks an assistant, and the answer is written while they watch.
- The newest message matters most, and people come back many times a day.

## Use something else when

- Each item is read once and then handled, such as an approval or a request: `list-detail`.
- The comments belong to one object, such as an order or a task: put them on that object's page, `record`.
- The assistant changes a document or a canvas beside it: `workspace`, with this layout in its side panel.
- People look for one old message in all conversations: `search`.

## Arrangement

Three panes side by side, each as high as the window. The page itself never scrolls; the list, the messages and the thread each scroll on their own.

1. **Messages**, the widest pane. From top to bottom:
   - Header, 56 px: the name of the person or group, and under it who is in it.
   - Messages in one column of at most 720 px, centred. Longer lines are hard to read. A short conversation sits at the bottom, next to the composer.
   - One line of 20 px for "Maya is writing…". It is always there, so nothing moves when the words appear.
   - Composer, in the same column. It is a sibling below the scrolling messages, never inside them. It grows from 1 to 6 lines and then scrolls.
2. **Conversations**, 320 px, at the start. Search on top, then one row each: avatar, name, last message on one line, time, number of unread messages. The one with the newest message comes first.
3. **Thread**, 360 px, at the end, only while one is open. The first message, the number of replies, the replies, its own composer.

Inside the messages:

- **Group by sender.** The avatar, the name and the time stand on the first message. Leave them out on the next one when the same person wrote it less than 5 minutes later.
- **Group by day.** A line with "Yesterday", "Today" or "Monday 14 April" before the first message of each day. A new day starts a new group.
- **Put everybody at the start side**, also your own messages. Bubbles on two sides fit a chat of two people on a phone, not a group.
- **Mark where the new messages start** with a line that says "New", in the primary colour. It stays until the reader sends a message or leaves the conversation.
- **Open at the "New" line.** With nothing unread, open at the last message.
- **Show an assistant's answer** as formatted text without a bubble: lists, code and links have to work.

## Actions

- **Main action:** send. The button is in the composer. Enter sends and Shift + Enter starts a new line; on a touch keyboard Enter starts a new line and the button sends.
- **While an assistant writes,** the send button becomes "Stop". The field stays open, so that the next question can be typed.
- **New conversation:** an icon button in the header of the list. It asks who it is for, and opens the conversation that exists already if there is one.
- **On a message:** at most 3 icon buttons over its corner, on hover and on keyboard focus: react, reply in thread, copy. On touch, a long press opens the same actions in a sheet.
- **Jump to latest:** a button over the end of the messages, only while the reader is more than 32 px away from the end. With new messages it says "3 new messages" and goes to the first of them.
- **Scrolling:** at the end, stay at the end when a message arrives or an answer grows. Anywhere else, never move. Sending a message always goes to the end.
- **Drafts:** keep what was typed for each conversation, and show "Draft:" in its row.

## States

- **Loading:** keep the header and the composer in place. Show 6 grey rows in the list and 5 grey messages of different lengths.
- **First message:** a new conversation says who it is with, one fact about them, and offers 2 or 3 openers. A press puts the opener into the composer; it does not send it. For an assistant, offer questions it can answer.
- **No conversations at all:** the list says "No conversations yet" and offers "New conversation".
- **No results:** repeat what was searched, 'No conversation matches "invoce"', and offer "Clear search".
- **Error:** in the place of the messages, with "Try again". The list and the composer stay where they are.
- **Sending:** the message is in the list at once, with "Sending…" after its text. The word goes away when it arrives; do not write "Sent".
- **Not sent:** the message stays where it is, with "Not sent", "Try again" and "Delete" under it. The row in the list says "Not sent" too, because the reader may have left.
- **An answer being written:** show the words as they come, with "Writing…" after them. After "Stop" the text stays, with "Continue".
- **No permission to write:** replace the composer with one sentence that says why and who can change it.

## Small screens

- **Under 768 px, one pane at a time:** conversations, then messages, then the thread. The back button is at the start of the header. Back in the browser does the same.
- While a phone shows the list, a message that comes in is unread, also in the conversation that was open last.
- **From 768 to 1279 px, two panes:** the thread takes the place of the messages, and the conversations stay. From 1280 px, all three.
- **With the keyboard open,** the pane is as high as what is left of the window: read `visualViewport.height`, because `100dvh` does not change. The header and the composer both stay in view.
- When the keyboard opens and the reader is at the end, keep the last message in view.
- Do not open the keyboard when a conversation opens. Focus the field at once only where there is a mouse.
- Text in the field is 16 px, or the phone zooms in when it gets focus.
- Below the composer, leave the room the phone needs for its own bar: `env(safe-area-inset-bottom)`.

## Mistakes

- The composer is the last thing in the scrolling area, and leaves the screen when people read older messages → a sibling below it that never scrolls.
- A new message pulls the reader down from an old one → stay, and show "1 new message".
- Messages run over the whole width of a 1440 px window → a column of 720 px.
- An avatar, a name and a time on each of five short messages → once for the group.
- "Failed to send" in a message that disappears after 5 seconds → "Not sent" and "Try again" under the message itself.
- A spinner until the assistant's whole answer is there → the words as they come, and "Stop".
- The thread opens over the messages at 1440 px → a pane beside them, so that both can be read.
- A failed message is typed again from memory → "Try again" sends the same text.
- Times such as "2 minutes ago" that are wrong when nobody updates them → "10:05".
