---
name: architecture-map
description: Design or document a system's architecture as one interactive diagram page that shows the apps, the modules inside them with the interface each one offers, and any state machines. Works for any tech stack and any input, such as an idea, a design doc, a feature request or an existing codebase. Use when the user wants to think through an architecture, split a problem into apps, services or modules, get clear separation of concerns, see how modules interact, or asks for an architecture or module diagram.
argument-hint: "[doc path, folder or description]"
---

# Architecture map

Turn the input into a design, then show it as one HTML page built from `assets/template.html`: diagrams the reader can select, a card for each module with its interface, and the decisions left to the user.

> The design is the work and the page only shows it. Finish steps 1 to 5 before touching the template.

## 1. Read the input

The input is the argument: a path, a folder, a description, or the conversation so far. If there is none, ask what to map and stop.

- **Read all of it.** For a codebase, also read the agent instructions (`AGENTS.md`, `CLAUDE.md`), the lint config and the build manifest. They hold rules the design has to follow, such as banned names or no interface with a single implementation.
- **Map existing code as it is first.** Mark anything you would change as a proposal.
- **Stay inside the user's stack.** Write names and signatures in the project's language. If no stack is chosen, write neutral signatures like `name(input) -> output | Failure`, and don't choose a stack for them.

## 2. Apps

An app is anything that runs on its own: a CLI, a server, a worker, a web or mobile client, a daemon, an extension.

- **Start with one app.** Add another only when something forces it:
  - a different machine
  - a trust boundary: one part handles input the other must not trust
  - a lifetime: one part must keep running
  - different privileges
  - a different release
- **List the outside systems too:** databases, third-party APIs, system tools the app runs.
- **Draw a `system` diagram** when there are two or more apps, or outside systems that matter. Its boxes are the apps and the outside systems. Each arrow says what passes and how: HTTP, a queue, a file, starting a process.

## 3. Modules

### Find the work

For each app, list everything it has to do, then group. Look in three places:

- every action a user can take: command, screen, endpoint
- every resource it touches: file, table, outside API, system tool
- every rule or decision the input states

Add what the input needs but never says, such as accounts for anything that syncs, and report it as an assumption.

### Test each module

A module passes when all four hold:

1. One sentence says its job, without an "and" that joins two jobs.
2. It owns something only it knows: a format, a store, an outside system, a rule. Every resource has exactly one owner.
3. Its interface is small, seven operations at most, and callers need nothing else from it.
4. You can say what it must never do.

### Layers

Put the modules in layers, top to bottom. Rename the layers to fit the domain, and use 3 to 5:

1. **Entry.** The app itself. It takes input, wires the modules and presents results. Only this layer talks to the user.
2. **Features.** One user-visible job each. They combine the layers below.
3. **Rules.** Decisions. No I/O, so the same input gives the same answer. Callers load the data and pass it in.
4. **Edges.** One module for each outside thing: storage, network, the OS, a third party.

### Arrows

An arrow means the box at its start depends on the box at its end: it calls it or uses its types.

- **Down, never up.** No arrow points up and none forms a loop. An arrow inside one layer is allowed. The page draws each layer as one row and puts the two boxes side by side, so keep such arrows to a chain and prefer down.
- **Remove what you can.** Try to remove each arrow. If the caller can pass a value in, the module doesn't need to fetch it. Fewer arrows is what makes a module isolated.
- **One contract between apps.** Two apps share one contract module that holds the formats and messages both must agree on, and nothing else. It sits in the lowest layer, since anything may use it.
- **One path per decision.** Each important decision (what is allowed, what is charged) has one path: its inputs, one rules module, then the modules that carry it out.
- **Failures go to the caller.** A module reports failure to its caller. Only the entry layer decides what the user sees. No module falls back to a weaker path on its own.

### Size and interface

- Use the fewest modules that keep all of this true, usually 6 to 16 for an app.
- A few lines of glue are not a module, so list them under "Left out on purpose".
- No `Manager`, `Helper` or `Utils` module that only forwards.
- The interface is the module's public surface in the project's idiom: functions, types, endpoints, commands or messages. It need not be an abstract interface. Follow the project's own rules on that.

## 4. States

### Find them

Look for things that move through states:

- anything long-lived: a session, a connection, a job, an install, an order, a wizard
- anything saved and then changed in steps
- anything two actors can change at once
- any handle with start and stop

For each one, write down:

- where it is kept: memory, disk, a database
- its states
- what moves it
- what is left behind when a step fails halfway
- who else can change it

### Pick the lightest form

Pick the lightest form that keeps it correct:

- **Linear and in memory:** a straight-line function or a scope, with no machine. If an interface hands out a handle to start, wait on and stop, replace it with one call that owns the whole lifetime.
- **Nothing may show until it is confirmed:** two steps, prepare then commit, such as plan and apply.
- **Two writers:** one owner, an append-only record, or a conditional update.
- **Three or more states with branches or loops, kept beyond one call or moved by outside events:** an explicit state machine. Give it to one module and draw it as a `states` diagram.

### Record the result

- A finding that changes an interface goes back into step 3.
- Each state that shaped the design gets one row in a "States" table: the state, where it is kept, what it moves through, how the design handles it.
- Name the ones that needed nothing in one line under the table.
- If nothing needs a machine, say so. Don't invent one.

## 5. Check and decide

- **Walk the main flow** from start to end using only the interfaces, and write it as numbered steps. A step that needs something no interface offers is a hole in the design. Fix the design.
- **Walk one failure** the same way. It often finds a missing operation.
- **Pull out the 2 to 4 decisions that are the user's:** questions the input doesn't settle and that would change the map. Give your pick with its reason, then the alternative and its cost. Decide everything else yourself.

## 6. Build the page

### Set up

Copy `assets/template.html`, which sits next to this file, into a working folder outside the repo, unless the user wants the page kept in the repo. Edit only two places:

- the `<title>` and the `<meta name="description">` at the top
- the `DOC` object between `DOC:START` and `DOC:END`. It ships filled with an example, so replace all of it.

The page lays the diagrams out by itself, so you only list boxes and arrows. In a diagram with layers it also picks the order of the boxes in each row. You don't need to read the renderer below `DOC:END`.

The page shows, in order: the system and modules diagrams, the cards, the states diagrams, the sections.

### The `DOC` object

```js
const DOC = {
  title: "…",
  eyebrow: "Draft 1 · from <the input>",
  lede: "…",                      // how many apps and modules, and how to read an arrow
  flag: "…",                      // optional: what the dot on a box means
  diagrams: [{
    kind: "system" | "modules" | "states",
    title: "…", intro: "…", caption: "…",
    legend: { solid: "calls", dashed: "starts as its own process" },
    layers: [{ id, title, note }],          // modules only, top to bottom
    nodes: [{ id, name, role, kind, layer, flag, job, api, owns, never }],
    edges: [{ from, to, label, dashed, hidden }],
  }],
  sections: [{ title, intro, steps | bullets | table | decisions }],
};
```

### Diagrams

- **Order of diagrams.** `system` first, then `modules`, then `states`.
- **Size.** Keep a diagram to about 14 boxes. Past that, draw one `modules` diagram for each app, and split a large app by flow, such as everyday use and updating, repeating the boxes both need.
- **Ids.** Unique inside a diagram. The same id in two diagrams means the same thing: an app in the system diagram and in its modules diagram, or a contract module two apps share. Give it its `job` and card fields once.
- **Order of boxes.** A diagram without layers reads in the order its boxes are listed, so list a system diagram from the user's side inward and states in the order they happen.

### Nodes

- **`layer`.** Every node of a diagram that has `layers` names one.
- **`kind`.** `app`, `module` or `external` in a system or modules diagram, and `start` or `end` in a states diagram. Leave it out for an ordinary module or state.
- **`role`.** A few words, at most 32 characters. It shows inside the box. Optional on a state.
- **Cards.** A node with a `job` gets a card.
  - `job`, `owns` and `never` are one sentence each.
  - `never` reads on from the word "Never", as in "Sends mail."
  - `api` is the interface as one string of code lines joined by `\n`, at most 64 characters a line, with `//` comments.
- **`flag`.** A dot on the few boxes that share one risk worth seeing at a glance, such as untrusted input, money or secrets. Use `true`, or a string that is shown as a note on the card. Set `DOC.flag` to what the dot means. Leave it out when nothing stands out.

### Edges

- **`label`.** One to four words on what passes or why. Every arrow has one.
- **`dashed`.** A second kind of arrow, such as starting a process. Name both kinds in `legend`.
- **`hidden: true`.** For an app that calls nearly every module: draw its arrows to the next layer and hide the rest. They still show when the app is selected. Say so in the caption. Every box keeps at least one visible arrow.

### Text

- `lede`, `intro`, `caption`, `job`, `owns`, `never`, a `flag` note and everything in `sections` take `code` in backticks and `**bold**`.
- Titles, names, roles and labels are plain.
- All text is escaped, so `<name>` is safe to write.
- `intro` stands above the diagram and `caption` below it.

### Sections

A section holds one of four bodies:

- `steps: ["…"]`
- `bullets: ["…"]`
- `table: { head: ["…"], rows: [["…"]] }`
- `decisions: [{ question, pick, alternative }]`

Use these sections, in this order, and skip one that has nothing to say:

1. The main flow, as steps that name the modules
2. One failure, as steps
3. States (the table from step 4)
4. One owner for each resource (table), for resources two modules could claim
5. Rules the map follows, leaving out what the project's own instructions already say
6. Left out on purpose
7. Assumptions, where the input was silent
8. Decisions for you
9. Build order, when the user is going to build it and the input has no build plan

### Built-in check

The page checks the map itself. A "Fix before sharing" box appears above a diagram when:

- an arrow points up
- the arrows of a modules diagram form a loop
- an arrow names a missing box or has no label
- a box has no visible arrow
- a `role` or an `api` line is too long

Fix the design, not the check.

## 7. Deliver

- **Look at it.** If you can open the page or take a screenshot, look once at every diagram, not only the top of the page. Confirm there is no "Fix before sharing" box and that the labels read well. Fix what you see. Look a second time only if the fix moved boxes or arrows.
- **Share it.** If the session can publish pages, publish it and give the link. The template loads only Google Fonts and one script from cdnjs. Otherwise open the file and give its absolute path.
- **Sum it up.** In the reply, give the layers and their modules in a few lines, what the states step changed, the decisions, and the assumptions you made.
- **Iterate.** On feedback, edit `DOC`, raise the draft number in `eyebrow`, and update the same page.

## Words

The reader comes to the page cold.

- Use short sentences in the active voice.
- Name things the way the input does, and don't add jargon it doesn't use.
- Say what a module does before how.
- An arrow label says what passes, and "uses" says nothing.
