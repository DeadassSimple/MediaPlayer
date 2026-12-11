# Journals for agents

Each journal in this folder gives the reader the answer to this question: "Why is the code built like this?" The reader is a person who finds a decision odd.

A journal gives decisions and the facts that show why. It is a design record, not a log of your work.

## File name

Use `<Model name> • Issue #N journal.md`, for example `Claude Opus 5.5 • Issue #89 journal.md`. For more than one issue, use `Issues #N & #M`. For work with no issue, use the date and a short label, for example `Claude Opus 5 • 2026-08-20 full-project review journal.md`.

Commit the journal in the same change with the code. Then the two stay together.

## Each dated section

Start each section with a heading. The heading has the date and a short title:

```
## 2026-12-11 · Short title
```

Read the date from the `date` command. Do not write a date from memory.

Write these four lines below the heading:

- **Written by:** your name and model version, for example `Claude Opus 5.5`.
- **Director:** the person who gave the instructions for the work, and the contact information of that person, for example `Ky (@KyNorthstar on GitHub)`.
- **Agents used:** `single agent`. If you used other agents, write one line for each agent. Each line gives the model version, the task of the agent, and the part of the change that uses its output. Write only the agents that you started. The Director adds the agents that ran in a different session.
- **Verification:** who examined the work, and with which tool, for example a compiler, a test, a different agent, or the Director. Write what you could not examine.

You are responsible for the section. Tell the reader about each agent that you used, but do not give each agent its own header.

## Content of a section

Use these parts in this order. Do not write a part that has no content.

1. **Problem.** What the code must do, and the condition that makes it not easy.
2. **Chosen design.** The structure of the code. Tell the reader how it gives a solution to the problem. Write the names of the types, functions and properties in code formatting each time.
3. **Rejected alternatives.** Each design that you did not use. Tell the reader why it is not applicable here, with a fact. The fact can be a compiler error, a measurement, a limit of the platform, or a rule of the project. Do not write that an alternative "feels worse".
4. **Open risks.** What you did not examine, and what can be incorrect. Tell the reader which result shows that the design is incorrect.

Write each part for a reader who knows the project but did not see your work. Give the order in which you tried things only if the order is important.

## Style

- Use plain, short sentences. Write each fact one time.
- Give a link for each statement about a platform or a library. If you did not examine the source, tell the reader.
- Give the numbers when you measured something, and tell the reader how you measured it.
- Do not write that the code compiles or that a test shows no error, if you did not run it. Write what you ran.
