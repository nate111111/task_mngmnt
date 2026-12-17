---
name: daily-review
description: Build a short plan for today from open, overdue and upcoming tasks. Use when the user asks for a morning plan, daily review, what to work on, or what is overdue.
---

# Daily review

1. Get tasks from the user's task source:
   - Vikunja: list open tasks, then filter for overdue, due today and due in the next 7 days.
   - Obsidian vault: search for unchecked `- [ ]` lines in the Tasks inbox and today's daily note, and read their dates.
2. Group the result: Overdue, Today, This week, No date. Keep titles as written.
3. Propose a plan of at most 5 items for today. Put overdue and dated items first. Say in one line why each was chosen.
4. Ask whether to save the plan. If yes, append it under a `## Plan` heading in `Daily/YYYY-MM-DD.md` (create the file only if it does not exist). Never edit or complete tasks during a review unless the user asks.

Keep the whole answer under one screen. Do not invent tasks or dates.
