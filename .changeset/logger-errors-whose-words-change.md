---
"@refraction-ui/react": patch
"@refraction-ui/astro": patch
---

The telemetry logger's receiver no longer takes a report for every exception whose message is new each time, one with an id in it, say. One type of exception from one `source` and top frame sends at most 10 different ones a minute, as one log name does; those past it are counted together, and the last of them goes when the minute ends, saying in `repeated` how many more there were. Another type, source or place has 10 of its own. What is sent still adds up to what happened.
