# Changelog

What each release of the platform brings. The newest is first.

## [0.12.0] - 2026-12-30

An update of 0.11.0 (`weavesim update`). **It breaks nothing**, but some numbers change: read *Changed*. **Stop no longer ends the server, and TypeScript models work again on an installed weavesim.**


### Changed
- **How likely something is, by a forecast, is corrected by its past.** `ask_forecast` asks the same question of the forecasts of the past and sees how often it came. Its `share` is now the corrected chance (`counted` is the plain count), and rules that ask a forecast read it: a rule may fire less often than before. `doubt.corrected = false` in the forecast's file turns it off.
- **The numbers of a run reach its end.** `final`, `min` and `max` in summaries, comparisons, what-ifs and studies include the state at the end of the run; before, they stopped at the last row of the log. Means and the rows are as they were.
- **The assistant and MCP clients find the tools for event models, networks, forecasts, studies and pictures of a run from a plain question**; `find_tools` searches the words people use.

### Fixed
- **Stop no longer ends the server.** Cancelling a running call (Stop on a run, or a cancel by the assistant or an MCP client) ended the whole weavesim process, and with it every other run and
  connection. It was so in every release from 0.4.0. The shipped program now ends that call alone, and the release test presses Stop on the shipped image.
- The fields for an address the server may connect to keep the cursor when the *Find a device* panel draws itself again; what was being typed could be lost.
- **JavaScript (TypeScript) models check and run again on an installed weavesim.** The image that `weavesim update` builds held the TypeScript compiler but did not say where it is, so checking such a model, or running a scenario with one, failed with `tsc: No such file or directory`. This was so in the released images before 0.12.0.
- The assistant's prompts stay with the chat they were written in: queued prompts are there when the chat is opened again, a question that is slow to go is no longer sent to a chat opened meanwhile, and a refusal is told in its own chat. The tab of a chat says how many prompts wait in it.
- A question the server refuses no longer stands in the conversation as if it had been asked.
- A scenario saved to the project is known as saved: later changes made outside are shown in the editor instead of being written over by the old text. The changes made by hand during the run are then in the editor too, once.
- A page or a recording that follows a fast shadow with a short history no longer loses rows between two reads.
- An Undo of a save is shown in the open scenario; typing while a file is being saved no longer raises a false "file changed" warning; "(my own)" model text stays with its project.
- The page refused every question to the assistant ("Your unsaved edits could not be saved") after the files of the open model were removed from the project's folder.

### Known issues
- The possible futures of a forecast have more peaks than the past does, which matters where a scenario or a study runs on them.
- The City weather example shows model warnings, and "now 0°" on its map when it has no measured value.
- Not tried: `weavesim connect` over a real SSH connection, `weavesim.cmd` on Windows, and reaching the page from a second physical machine.

## [0.11.0] - 2026-12-30

An update of 0.10.0 (`weavesim update --yes`). **It breaks things: read the parts marked breaking before you update.** The page and every program now need the access key, so **download the launcher again** after updating. The tools of the machine are new, so this update downloads more than usual (about 210 MB).

Models made of events, studies that look for the best choice, forecasts, and pictures that show a run: networks, the events one after the other, comparisons, charts over rows and stories.

### Changed
- **Signing in** (**breaking**). The page and every program need the access key of the projects folder; the server prints a link that signs a browser in. An agent client set up with `curl .../api/v1/session` sends the key instead.
- **After updating, download the launcher again** (step 2 of [docs/install.md](https://github.com/weavesim/weavesim-release/blob/main/docs/install.md)): `weavesim update` does not replace it, and the old one has no `key` command and prints a link without the key. Until then, `weavesim logs` shows the link, and the key is in `.platform/access-key` of the projects folder.
- **Other machines are served over TLS only.** An update turns it on for a server that was published to the network; run `weavesim --open up` again with the new launcher, so that the certificate names your machine.
- **A dashboard wider than the run's area narrows its columns (to 6 px) instead of scrolling sideways;** rows keep their height, so a block is now narrower in a narrow pane than in full screen.
- **Rumoca is v0.11.1** (the fork's branch `platform-0.11.1`; before: v0.10.4 with seven patches). The fork carries three changes now: a restart of a session with new first values of its inputs, instances shared by the sessions of one model, and one scratch memory for all modules (without the last two the page runs out of WebAssembly memory). A new toolchain, `tc-4`.
- **A syntax error is `syntax-error`** where the engine now names the unexpected word (it was `compile-error`).
- **The generated C of the example projects is regenerated** with v0.11.1; a project that commits generated C has to regenerate and validate it.
- **The code generator no longer refuses a long chain of assigned variables** (the `expansion` rule of the controller subset is gone): v0.11.1 writes such a chain in C that grows with its length, not exponentially.
- **The plate, block and `chiller_vsd` examples drop their engine workarounds.** The plate and block means are `sum(T)`, without running sums. `chiller_vsd` reads its inputs directly in its decisions, without following states, so its outputs `cmdF` and `enF` are gone.

### Removed
- **The tools `create_rigid_model`, `create_body_model`, `create_shape_model` and `create_scene_model`** (**breaking** for a client that calls them by name). Each did one kind of case. What they made is made with the general tools: `create_model` with `copy_of: "platform:<model>"` and `parameters`, `edit_scenario` and `edit_dashboard`.

### Added
- **Event models** (a model of kind `event`): tables, networks of nodes and links, events in time order, limits and checks that hold after every event or undo it, formulas, path rules, and a TypeScript handler. They run beside Modelica, C and JavaScript models, over a history, a live stream or a folder of files, and go on after a crash with nothing lost or taken twice. The kind `network` has its own file, page and tools (`describe_network`, `save_network`, `edit_network`); `save_event_model`, `check_event_model` and `try_event` are for the model.
- **Studies** (`<name>.study.toml`): which numbers, names or members of a set are best for an aim within limits, tested on data that was kept back, with chance counted. A study can stop and go on, watch new data and suggest (it writes nothing by itself). `save_study`, `check_study`, `run_study`, `read_study`.
- **A search method of your own** in a study (`<name>.method.toml` with TypeScript), and `compare_methods`, which says which differences are more than chance.
- **Forecasts** (`<name>.forecast.toml`): the method is chosen by trial on the past beside a simple rule, with a band, possible futures and causes that a person accepts; a service or a table from outside can take part. A scenario, a study and a workflow can go by one, and the server keeps it up to date. `save_forecast`, `check_forecast`, `run_forecast`, `read_forecast`, `ask_forecast`, `propose_cause`, `accept_cause`.
- **A model checked on many made-up cases** (`try_many_cases`, **Many cases** on the page of a model, `[many]`, `[always]`, `[when]` and `[same_as]` in a test file): the smallest case that breaks a rule is shown.
- **Examples** `epidemic`, `repair-crew`, `payments`, `deliveries` and `pod-scaling`; three new chapters of the user guide.
- **`payments` as in a real payment channel network** (`hard_day`): payments that take time and lock what is on its way, balances that the one who pays does not know, and payments in parts, each a parameter; and `buy_incoming`, a study of how much incoming capacity a new node should buy. The user guide has the pattern for anything that takes time and may fail on the way.
- **The tour and Getting started** tell of event models, networks, studies, forecasts, pictures and stories.
- **Pictures of a network** (`[[network]]` of a dashboard, `show_network`): the whole, its groups or the details around a node; colour, size and width by a column or a formula; places, layers or a layout by the links; the way an event took.
- **The events of a run one after the other** (`play = true`, `show_events`): step, play and go to one, with what it changed and why others were refused. A model records its tables and ways by default, up to a number of rows that is a setting.
- **Things side by side** (`[[compare]]`, `show_comparison`): moments, runs, changed settings or the choices of a study, with what is different.
- **Charts over rows** (`[[plot]]`, `show_chart`): how values are spread, two numbers against each other, a number for each group, flows, small multiples; of a run's tables, a saved query, a study, a forecast or a dataset.
- **Stories** (`<name>.story.toml`, `save_story`, `show_story`): a run explained step by step, a sentence beside a picture. Its numbers come from the run and cannot be typed. An assistant's sentences are drafts until a person keeps them.
- **A share link shows a story**, and a shared dashboard its networks, events, comparisons and charts, tables and maps. Who opens it chooses how a picture is looked at and runs nothing.
- **A run that goes on** (a shadow) is read by every tool that reads a run.
- **What has to be made first is offered where it is missing.** A comparison, a chart, a story or a scenario that needs a study or a forecast which this copy of the project has not made has a button for it; the error of the tools has `make`, the tool and the file.
- **A run knows every column of its network's file**, also those the model does not use: a picture by place, a chart by kind.
- **A rule can ask a forecast.**
- **Forecasts, search methods and saved queries can be renamed**, and a workflow or rules file follows a rename or a move of what it names; a delete of what it uses is refused. An approved workflow that is changed so needs its approval again.
- **Ready models of the platform**, copied with `create_model` (`copy_of: "platform:rigid_body"`, `water_body`, `sphere`, `cylinder`, `torus`, `sheet`, `scattered_places`, `rising_bubbles`) with the copy's own parameter values; `find_example` names them with their parameters.
- **`edit_dashboard` builds a 3-D scene**: `add_entity3d`, `edit_entity3d`, `delete_entity3d`.
- **A saved test may set an array parameter** (`[test.params]`).
- **An array parameter can be set** by `edit_model` `set_value` and overridden in `simulate_model` `params`.
- **`simulate_model` takes an array by its name** in `signals`: `pos` gives `pos[1]`, `pos[2]`, `pos[3]`.
- **The dashboard editor has forms for a profile chart, a table, a map and a 3-D scene**, to add, change and delete them; `edit_dashboard` has the same operations (`add_table`, `edit_table`, `add_scene3d`, `edit_map` and their pairs).
- **A dashboard can name its profile chart** (`[[profile]]`: the shape of an array, point by point, at the moment the time bar is at).
- **A `csv_tail` source reads many more times**: a date and a time in two columns, day-first and other patterns, epoch seconds, milliseconds or microseconds, a spreadsheet serial, and a time zone for times that carry none (`time_column`, `time_format`, `time_zone`, `on_bad_time`).
- **A table of live rows that was full says what it lost**: a saved query answers `tables_cut`, `list_sources` carries the tables, and a table or map block shows it next to the row count.

### Fixed
- **A source whose login is refused is no longer shown as connected** for the moment before its connection is closed.
- **Play of a run's events takes the time that was chosen.** It went through every event, 4 a second, whatever the run's time bar said: a day of payments took 18 minutes. It has "whole run in 10 s" to "5 min" now, by the clock, and the run's time bar sets it too; a run with many events begins so. At so many events a second it says how long that takes. `play_in_s` of a `[[network]]` sets it. The time bar of keyed charts goes by the clock too.
- **Whole, Groups and Detail answer the press at once**, and say that the picture is on its way when it takes longer than a moment.
- **Pictures, charts and events of a run come much faster.** The first picture of each level read every recorded moment by itself (4.5 s for `deliveries`, now 0.15 s, and the next level a few ms); a chart started a process for each of its questions (0.4 s, now 0.1 s). A comparison whose moments are fixed is not asked for again while the time bar moves, and the page reads the runs of the open project only.
- **An event model runs in about 70 % of the time** (`payments` `hard_day`, 106,216 events: 12.1 s, now 8.6 s), with the same results.
- **What is typed in the allowlist of a source stays** when its card is drawn again at that moment; letters were lost, and an empty allowlist could be saved.
- A shadow that is opened while the one before it is still being saved stays open; the end of the save closed it.
- The PLC stage of code generation gives the two servers of the runtime ports that differ; once in many thousand runs they had the same one and the run ended after a minute.
- **A job that still runs keeps its record and its folder** in the server: they were removed when 100 newer jobs of the project had ended, which a forecast that is often made anew reaches while a long study runs.
- **A help file of another shape** (`[item]` where `[[item]]` belongs) no longer keeps the dashboards of all projects from being shown.
- **The run on the page follows its dashboard.** A chart or a 3-D view that an assistant or another client added was missing until the next run, and a dashboard changed while a run went on held its charts still until the end.
- **What is said under a scenario's text is of the text there is**, and the help in a diagram's details stays when a file of the project changes.
- **The time axis of a long run** has as many labels as fit, in days from two days a step on; a run of months had one for every day, over each other. Large values on an axis are written `2 M`, not `2.00e+6`.
- **A dashboard with a name of its own** makes its series for each row of a config (`for`) in the run view too; only the shared one did. A chart with a title and one signal shows the title.
- **The runs of a copied project are kept** beside those of the original: a run's id is made of the project too, so the ids of runs change once with this version.
- **A question to the live rows can change nothing**: it runs in a transaction that only reads, and the check of its words no longer overlooks a statement behind a `$` or `INSERT OR REPLACE`.
- Undo is ready at once when the Files tab says that a file or a folder was deleted, moved or copied.
- Saving the tags, a note or the protection of a dataset leaves its page as it is: a chart that is drawn and a file that was exported stay.
- The report of a study or a forecast that is read again and is the same stays as it is: what was said below a button, what is typed and what is folded open are kept.
- A sentence of a story that is changed on its page takes the numbers it no longer has out of the file, and one with a number that the step does not have is refused before it is written.
- A story is read from the run that is kept, and its scenario is not run again for each reading.
- A comparison and a story answer with the id of a run that was asked for by its name, so a link can be made of them.
- Renaming a config follows references that name it by a part of its dotted name.
- The page of a study, a forecast or a network takes what its own form or import wrote where it stands, and is not made anew: a form opened or an answer given meanwhile stays.
- What is typed in the form of a study or a forecast while it is being saved stays, and Run is there again when the list shows what was made.
- The Files tab keeps the plan of a move, a question and a button that waits for its second click when the files of the project are read again meanwhile.
- A view of a run that goes on asks again when the server could not be reached for a moment.
- A condition of a scenario that compares with a text holds in a run of any length.
- **A diagram was taken for changed when another project was opened**, with an empty text that a later save would have written. A sentence of a story that is being written stays when an answer arrives meanwhile.
- A person who presses a button twice is not told to stop repeating a call; that advice is for an assistant.
- A compile error in the model editor names the file edited, not `model.mo`; charts drawn without a grouping show the signals' units; the dataset import form offers `signals`, the columns to take; a time field of a form is labelled `from`, not `from_ns`; opening an example asks for no missing file; an example value in the New dialog reads "e.g. ...".
- The warning that a file changed under typed text sits above the editor, not inside it; after "Discard my text" the editor follows the file again, so a later change is not written over; saving while typing on raises no false warning; a queued prompt sent by hand that cannot be sent stays in the queue.
- A queued prompt is sent once, and stays in the queue also when the server refuses it; choosing "(my own)" closes the model, so no save writes the scratch text over it; the Help page's runs name the model's file.
- "Stop, then send" sends that prompt only (the one after it went at the same time and was refused); a prompt refused after another chat was opened stays in sight; "(my own)" keeps its Tests tab and Undo.
- Another writer's change is told also when it matches words once typed here; "(my own)" text comes back on returning to it; a prompt that cannot be sent keeps its place in the queue; a double click on a queued prompt sends it once.
- A save from the editors or the source view is not taken for another writer's change while the page reads the file again; "(my own)" keeps its class name.
- **The numbers of a run are taken from every logged row**, not from 1000 samples: `run_what_if`, `summarize_run`, `compare_runs` and `sensitivity` could miss a short peak, so their answers can differ from before.
- **A run that begins after the end of its recording is refused**; it silently kept the last row.
- **A workflow's `call: http` works on a server**; it was always refused.
- **A workflow that is switched off** no longer runs a start that was waiting for its job, and one that saves a scenario no longer waits for a check that waits for it.
- **An open file's page follows a change made elsewhere** for every kind of file.
- **An entity of any kind can be renamed**; a transform was refused with "has no main file".
- **Workflow and rules files are part of a project's ZIP, its copies and new projects from a template**; they were left out.
- **Test of a source** reads a slow device once; it went on for 10 seconds. A recording counts a row when it is in the file.
- `run_what_if` and `sensitivity` take the parameters of Modelica models.
- **Text typed and not saved could overwrite a newer version of its file**: typed text given back after a tool, the assistant or another program changed the file now says so above the box, with a button to show the file's text, and sending a message to the assistant saves nothing until that is settled.
- A queued assistant prompt that cannot be sent stays in the queue; the Agent tools tab keeps an input typed over the example; "Run now" on a workflow an event starts gives `null`, not an empty text, for data not filled in, so the workflow's defaults apply; the event box keeps the focus while the screen is drawn again; a plug-in whose call outside a run step trapped is not used again.
- The developer web build (`make weavesim-dev-web`) loads models again: the engine's math functions have names of their own, and the linker no longer accepts duplicate symbols.
- Settings, Backends: a button pressed while the list was being read again keeps its answer, and a card no longer shows the word `null`.
- The project tree is moved over with the arrow keys, Home and End, and keeps the focus when it redraws; a write refused in a project without the package layout says what to change.
- Tool descriptions no longer name a `[web]` table that projects do not have.
- The Sources tab makes a simulated device from a source; a dataset import names the row whose value is no number.
- A new rule says at once when no source has its signal; the assistant's Send is off while a question is on its way; a new model or scenario is not put in a doubled folder.
- The Data and Archive lists show a run's time as seconds, not a date in 1970, and no column is cut off.
- A tool form's help is cut at the end of a sentence or a word.
- The model editor works nothing out from settings the model refuses, and a curve with no unit has no empty brackets.
- **A misspelt table or key in a Field data mapping is refused** with the ones it takes, instead of being ignored.
- **Values in the examples' own diagram symbols are readable in the dark theme** (Solar Pump, Sail, the motion rig).
- **The header tells of ended jobs for the open project only,** and successful ones are one line with how many more.
- **Projects with one title are told apart** in the Project list by their folder names, and Run in a project with no scenario says there is none.
- **A chart of a constant value has ticks that differ,** and Summary shows what the scenario's `[summary]` computed when the dashboard lists no summary rows.
- **`generate_block` builds when it is run through `call_tool`** over HTTP MCP and REST, as a client of the basic profile has to; it answered `needs-server`.
- **The welcome card no longer calls the example projects read only,** a refused path that starts with `project/<name>/` is told to drop it, and messages name the Orchestration tab as the page does.
- **Live data says when the recorder keeps nothing** (no channel has `record_every_ms`), and no longer points at the removed `[web]` settings.
- **Each Archive form has its own field ids,** so a label names the field of its form.
- **A source, shadow or sim file with inline tables can be saved from the page,** and a file that is not TOML is refused with its line and reason.
- **Connect with a file sink runs:** the workflow it writes names the file and adds each message to it.
- **Live data:** a source card's heading is a row again (the page header's style no longer reaches into cards), the shadow example shows a path of the package layout, and Record and Stop are not offered for a shadow that has ended.
- **A workflow from a template can be tried:** one an event starts has a box for the event's data; a copied template takes the project's name as its namespace; an empty value is said once ("not null").
- **Agent tools offers inputs that work:** the tool's own keys and the open project's files, and it lists only that project's files. The Workflows lists use the height when no file is open.
- **The Map no longer reports broken connections that are not broken:** a scenario's C component types and bare `.mo` models are found, and the sentence says the noun once.
- **What "+ New" makes is complete:** a new Modelica model passes its saved test and its ports have descriptions, a new group of models exposes its one component's ports and so loads, and a new scenario is described and listed as unfinished (a warning) until it has a component.
- **Text typed in an editor and not saved is kept** while something else is opened; the header says how many files are not saved, and the browser asks before the page closes. It was thrown away, under "All changes saved".
- **A run no longer fails with `WebAssembly.Instance(): Out of memory`** after many runs in one tab: the instances of C components are used again, each with a new memory.
- **Over MCP, a new or copied project is named by its address** (`/mcp/<name>`), not by a `use_project` that the connection does not have, and `copy_project` with `dry_run` makes nothing (it made the copy).
- **A walker walks.** A copy of `water_body` with `walker` 1 is denser than water unless told otherwise, and its cruise thrust overcomes the friction of the floor (before, and in the removed `create_body_model`, it stayed where it was).
- **`set_value` refuses a value that goes on to the next line** instead of replacing its first line only, and sets a parameter declared after another on one line.
- **A ready model refuses a count that is not a whole number in range** (`N` and `M` from the template's least, a mesh up to 2500 points, `NJ` and `NF` up to 32), and takes a shape's size as the usual value of its input.
- **The 3-D model of the New dialog is one step:** one Undo takes the model, its demo scenario and its view back, a refused step leaves no files, and a typed size is kept without a scenario.
- **A change of several files in the page keeps what it has made** when it reads a file that is not there.
- **Typing a login is not interrupted** when the discovery panel is drawn again: the cursor stays in the field (before, the next keys went nowhere, and Save could send an empty login).
- **`set_value` replaces the whole value.** On a parameter declared with an expression (`V = 4 / 3 * pi * …`) it replaced only the first number of it, so the model got another value than the one asked for, without a word.
- **The saved tests of a copy of a ready model hold** when the copy changes a parameter (gravity, the water body's volume, mass, drag and tank, the rigid body's drag); `pi` of the shapes is a constant, no longer a parameter.
- **A `call_tool` with a key beside `name` and `input` is refused.** For the tools it routes by name the key was dropped, so a `dry_run` put there made the change.
- **A time that a `csv_tail` source cannot read is told and counted.** It was silently replaced by the time the line was read, and a spreadsheet serial was taken for seconds after 1970.
- **A table or map block gets all the rows its query returned**; a large answer was cut to 20 rows on its way to the page.
- **A large file or replay no longer holds the live sources**: a `csv_tail` file is read in pieces (200,000 rows: 0.45 s, before 5.8 s), a replay reads a piece at a time (30,000 rows: about 3 s, before 88 s), and a restart does not record the same rows again.
- **Arrange keeps the page where it is when one block is moved or resized**, including the charts the page makes by itself, and what is shown while dragging is what the drop writes.
- **No container of the repository's scripts writes files as root** in a folder of yours.

### Known issues
- A scenario saved with **Save to project** can still count as unsaved, and a later change from outside can be written over.
- The assistant: queued prompts can disappear after switching chats and back, and a refused prompt can still show as sent.
- The City weather example shows model warnings, and "now 0°" on its map when it has no measured value.
- Not tried: `weavesim connect` over a real SSH connection, `weavesim.cmd` on Windows, and reaching the page from a second physical machine.

## [0.10.0] - 2026-12-15

An update of 0.9.0 (`weavesim update`). **It adds; nothing was removed or renamed in the file formats or the tools**: a project of 0.9.0 opens as it is. The one rule that is new for existing files is under *Changed*.

Live data you can read, filter and keep: rows that a feed hands over are held by key, drawn only as far as they are in view, and can be recorded and played back.

### Added
- **Live rows are kept by key.** A source with a table of rows (ships, cities, machines) keeps the latest row of each key and a bounded history in a store the server queries in place. A full table says what it lost, by a rule that is a setting; a cut answer says how many rows matched.
- **Blocks that draw only what is in view.** A block of a saved query draws the rows in view, sorts them, and says how long it has waited, what failed and what was cut. Blocks that draw a series for each key (charts, maps, 3-D views) are thinned by the server and share one time cursor. A map draws at most `max_points` by a named order, with sizes and labels that fit, and its view is snapped outward to a grid on a shared link.
- **Controls on a block.** A block gives the parameters of its query a value, a config value or a control for the viewer, kept by the viewer and saved as the default view (`set_param_default` makes a control start somewhere else for everyone, in one edit of the dashboard). A **key picker** lists a query's keys, searchable, one or many. Options can come from a query and parameters can depend on each other; `IN (:list)` binds one value for each item. A shared link sets only the controls.
- **A saved query declares its columns** and is held to them; a query's parameters have the types and checks of config values (choice, list, limits, labels). A statement reads only the tables it names, and the blocks of one query share one request a beat.
- **A source says which parameters its request applies**, from a config; the platform applies every other one and says it was late, with the rows read and kept. A database source says what its last poll returned, how many matched and whether the row cap cut it.
- **A config can take its rows from a saved query** (`rows_query`, `max_rows`): the server keeps them in the project's `.platform/config-rows` (never as a project file) and the keys are the instances. A keyed chart draws what the run simulated for each key beside what the query holds.
- **Recordings.** A source can keep the rows it hands to its consumers (the processed tap) or what its producer sent (the raw tap) with the definition it was read with, in segments (Parquet once full) bounded by size and age, both settings. A **recording source** plays what another source kept, in event-time order at a speed you set, with a start, a window and a loop; rows it played are said to be replayed, with the hash of what the recording held, and a run made of replayed rows names the recording and its hash in its manifest. A raw replay converts again what the producer sent, with the definition kept in the recording or the source file as it is now.
- **Compare, payload and aggregates.** The **Live data** tab reads a recorded source back: what a conversion gives against what was handed over, row by row and key by key with the largest differences; the raw payload beside the converted row for a key and a time; and what the bounds took. **`read_recording`** is the same as one read-only tool (`compare`, `payload` or `aggregates`; the source is named, not a path). A window can be pinned so that the bounds keep it, and the rows a recording lets go are kept as an aggregate for each key and time bucket.
- **`[rows.dataset]` in a source** declares the roles of a table's columns (key, time, value ...), is checked against them, and is kept in the manifest of the recording.
- **Settings** for the row ceiling of a saved query, the defaults of keyed blocks, and the bounds of the tables and the history (`query.row_ceiling`, `block.series_default`, `block.points_default`, `live.table_rows_default` and `_ceiling`, `live.history_rows_default` and `_ceiling`), set in the Limits section of the Live data tab; a file that asks for more than a ceiling is refused with the ceiling in the message. `record-failed` is a new message code.
- **A short tour** of what weavesim does, in `docs/tour.md` of this repository and linked from its front page: text diagrams, and examples that the guide's own test runs. The README of this repository now says what weavesim is.
- **Chapter 18 of the guide, "The examples that come with weavesim"**: every example project that a new server holds, which scenario to run first and what to look at, with four pictures made from the page.

### Changed
- **Six column names are reserved** in the `[[rows]]` table of a source: `_time`, `_quality`, `_key`, `_t`, `_heard` and `_seq` are the table's own, and a column with one of them is refused with `rows-column-reserved`.
- **The guide says how to connect an agent client and what to do when it does not.** Chapter 12 has "An agent client (MCP) does not connect" (`token-refused` when no token or an old one is sent, `role-refused`, `no-project`); chapter 14 says the session token is needed on every request, the first included, and that the page's address is not the MCP address; chapter 11 and the Agent tools tab point to it, with the `claude mcp add` command.
- **The install guide, the tour and the public README say which machines weavesim runs on**: Linux on x86-64 with Docker (Podman tried by hand), Windows through WSL 2 (not tried), no arm64 images, macOS not tried. A check keeps them equal to the install guide.

## [0.9.0] - 2026-12-10

An update of 0.8.0 (`weavesim update --yes`). **It breaks things: read the parts marked Changed and Removed before you update.** Projects are not migrated: forms that changed (sets, `drive`, workflows and rules, the dashboard grid) have to be rewritten, and projects kept only in the browser are no longer read.

Sets of things, each with a live value: a set of cities, machines or pumps is made once, each member reads its own live value, and a web API that answers for many places is asked ONCE for all of them. **This is a breaking change to four forms; the platform names each in its error message.**

### Changed (breaking)
- **The dashboard grid is in cells of 10 px, the same size in every window**. Before: 12 columns stretched with the window and rows were `row_height` px, so a layout looked different in the pane and in full screen, and Arrange's moves jumped a whole column. After: `[layout] cell = 10` (5 to 50) says a block's `row`, `col`, `span` and `rowspan` are cells; a larger window shows more of the canvas and a smaller one scrolls it; a block sits 4 px inside its cells; Arrange snaps to cells (Alt + an arrow moves 5 cells, with Shift 1; Shift + an arrow resizes 5, with Ctrl 1). A dashboard written before (no `cell`) is read as cells and looks the same; the first change to it writes it in cells (`columns` and `row_height` go, `cell = 10` comes). `set_cell {px}` is new; `set_columns` and `set_row_height` are refused with what to use; the numbers every operation carries are cells. The diagram can be scaled to 4 times and is fitted again when its cell changes size.
Four patterns changed, each with a before and an after:

- **`each` is `for`.** Before: `[component.weather] each = "cities"`. After: `[component.weather] for = "cities"`. `each` is `key-unknown`. Inside a `for` block, a reference to something made for the same set means the member's own (`weather.temperature` is Pune's in the Pune entry), so `{row:id}` is no longer written in a reference: it is only filled in texts (a label, a title). `config_params` is gone with it: a parameter takes the member's value with the typed form, `latitude_config = "cities.latitude"`. The new codes are `for-scope-missing`, `for-set-mismatch`, `name-clash` and `instance-clash`.
- **`drive` is a live binding of the scenario.** Before, in the shadow file: `[[live]] channel = "load" drive = "plant_in.cpu_load"`. After, in the scenario: `[component.plant_in.live.cpu_load] from = "server.load"` (a port of a model, a channel of an input component or a setting of a C component; `offline`, `on_stale`, `on_bad`, `scale`, `offset`). A shadow file holds only the comparisons, and a shadow with no comparison is a model that follows the plant. `drive` in a shadow file and in `save_shadow` is refused (`key-unknown`, `bad-input`); `drive-invalid`, `drive-twice` and `shadow-empty` are gone, and `shadow-nothing-live` replaces `scenario-unused`. `edit_scenario` has `bind_live`, `unbind_live` and `set_for`, `suggest_mapping` proposes bindings (`bind`, `scenario_text`), and the page writes them (Use in a scenario, Attach a source).
- **A source about a set is one call.** Before: `[source] each = "cities"` made one source for each row, and a bulk answer (one call, an array) could not be wired to the instances. After: `[source] about = "cities"` makes one source, asked once for all the rows (`{rows:latitude}` is the column joined with commas), and each member reads its own element; `[about] per_call` asks for fewer rows in a call (`1`: one source for each row) and `[about] transform` reads an answer a path cannot. `about-count` marks a call whose answer has the wrong number of elements.
- **A model can be told that a reading is missing.** Before, a sentinel (`-400`) stood for "no reading". After, the model declares a Boolean input and names it, `[in.t_meas] valid = "t_meas_valid"` in its model file, and a binding with `on_stale = "flag"` publishes `<component>.<port>_valid` (the model is told, and a map point can draw the place hollow). `valid-unknown`, `valid-not-boolean`, `flag-needs-valid` and `live-offline-missing` check it.

### Removed
- **The migration of projects.** All projects are expected to be in the current format, so the platform no longer has: `weavesim migrate` (and the container's `migrate` command), the read-only open mode for a project in an older or newer format (`needs-migration`, `project-too-new`), the API routes `GET /projects/{p}/migration`, `POST /projects/{p}/migrate` and `.../migrate/restore`, the `format`, `current_format`, `needs_migration` and `too_new` fields of a project, `project_format` in `GET /version`, the "Migrate" notice of the page, and the `needs_migration` flag of a release (a manifest that still carries it is read and the key ignored; the installer and the updater no longer ask for a yes for it).

### Fixed
- **New shadow... pressed as soon as the Sources view opened gave a form with no source and no rows**; the form now waits for the list of sources.
- **The shadow editor showed the text "nullnull".**
- **A live chart could show axes and no lines.** The live window (5 minutes by default) is in scenario seconds, and a source sampled every 10 minutes put one row of each series in it: a line needs two, and no dots were drawn. Now a series with fewer than 3 samples in view is drawn as dots, and a following live window is widened to hold at least 3 rows of the source.
- **A project with a large file made the page show no project.** The list of the projects opened every project of the folder, the page read every project's files (with their contents) one after another before it showed anything, and each listing of a project's files read and hashed every file of it: a recording of 1.6 GB in a project's `data/` folder took 2.7 s for every listing, about 25 s in all, with an empty list and no message. Now: the list of the projects is made from the manifests and opens no project; the page shows it at once and reads a project's files when it is chosen; a listing reads only the folder asked for; `data/` at the top of a project is not the project's files (not listed with its files, not hashed, not versioned, not in the History; a folder named is listed); a file of more than 1 MB has a version from its size and time, not its content.
- **`capture_view` of a canvas was blank.** A capture of an element that is itself a canvas (`selector = "canvas"`, the canvas of a map or of a 3-D view) came back the right size and one colour: the copy of the canvas had no parent to be replaced by its picture, so the empty copy was drawn. A block that holds a canvas was not affected. The test now counts the colours of the picture, not only its size. This is for a 2-D canvas (a map); a 3-D (WebGL) canvas that keeps no drawing buffer can still give a blank picture outside the frame that drew it, which is not changed here.
- **The dashboard keeps its shape in full screen** (done first by growing a row with the grid's width; replaced by the cells of one size under *Changed*, which do it without scaling). A row of the grid is `row_height` px up to a grid 960 px wide and grows with a wider grid as a column does (never below `row_height`), so full screen is the layout made larger, not the same heights under wider blocks.
- **A chart in a cell draws its lines in the cell.** Its legend takes at most a third of the block (entries on a line, scrolled past that) and the plot is sized from what the page shows: the plot no longer shrank to a strip when the legend changed after the layout, and no longer swung between two sizes.
- **Save diagram on the diagram's bar.** A change made with Edit diagram showed nowhere near the diagram, and its Save was under the scenario's Build, Diagram file. The bar now shows **Save diagram** while the diagram file has changes that are not saved.
- **A zoom of the diagram stays while a run or a shadow draws.** Each draw fitted the diagram again, so + and − were undone at once; it is fitted now when the view changes (another tab, the diagram placed or taken out), not on every draw.
- **A watched shadow adds no chart a dashboard did not ask for.** With `auto_charts = false`, a compared signal that none of the dashboard's charts draws is not given a chart of its own.

### Added
- **Refresh without a reload of the browser.** A change made on disk by another program (an editor, git, an agent working in the folder) is not reported to an open page, so it used to need a reload of the browser. A **Refresh** (↻) on the project bar, the tree and the run panel reads the project again and draws what is open again, and says which files were different. The assistant has `refresh_view {scope?}` for the same, and is told to call it after changing files and never to ask the person to reload.
- **Refusals that say what to write.** A time-varying signal given to a `kind = "input"` channel is told the kind that takes it (`replay`); a scenario that names a model file from the project instead of its own folder is told where the file is and the path to write; a dotted `set_param` key on a kind with no override table says how the setting is written; an `edit_model` op that names something the model does not declare says why and offers the closest declaration; an assembly op that names a member the group does not have offers the closest member. The JavaScript twins say the same.
- **A compile error names the file it is in.** The place marker is `[tank.mo:4:7]`, not the placeholder `[model.mo:4:7]`, through `compile_doc`, the saved tests, the simulator and every tool call; the page's in-memory buffer is still `model.mo`. The corpus replays of the Rust and wasm tools compare these calls with the file name masked (the line and the column are compared).
- **`create_model` offers its default ports only while their names are free.** An input `u` and an output `y` are not added over a port of the same name, including a port written as a bare string.
- **A project is clean when `check_project` says `ok` and has no `warnings`.** `check_project` and `describe_project` now return what the build of each scenario says about its components (the advice of the models with the period the scenario gives them), once for each kind of component (`component-warning`), where a person saw 24 of them and an assistant none. The LLM eval judge fails a run that adds a warning the seed did not already have.
- **The false warnings about the engine are gone.** `condition-reads-input` and `periodic-event-unsupported` said the engine cannot follow an input across a threshold or repeat a periodic event; it can, and every model that obeyed them carried a follower state for nothing. Guide rules 3 and 4 say what is true: a flag or a threshold on an input is written on the input, and `when sample(0, Ts)` fires at every tick.
- **A block dropped on another swaps with it.** In Arrange (and `place_block`, `move_block`), the blocks in the way are still pushed down, and a block that was pushed now goes back up into the cells the moved block left, so moving the top block down puts the one under it on top. Nothing else moves: a wider or taller block, or a drop on free cells, changes no other block, and a blank row left on purpose stays blank. The change message says which blocks were pushed down and which moved up. Maps and tables can be placed (`place_block`, `set_span`, `set_rowspan`, `clear_layout`).
- **A table of live values.** A dashboard `[[table]]` takes lines, `[[table.line]]` with `[[table.line.cell]]`, as an alternative to a saved query: one line for each row of a set (`for = "cities"`), each cell a text or the latest value of a signal with `digits`, `unit` and a `valid` signal (a value that is not good is crossed out). The city-weather example shows the cities, the model's and the measured temperature and the error as a table.
- **The shadow follows what the project's sets are.** One comparison entry with `for` covers a set; `on_set_change = "notify"` (default: the status says what differs, `set_changed`) or `"restart"` (it starts again on the rows the project has now); a dataset feed finds a member's column (`temperature[3]`, `temperature.pune`).
- **The map says more.** A place's label and tooltip take live values (`{value:.1f}`, `{signal:name:.1f}`, a second line), a legend, a table shown when asked (`table = true`), and a place whose value is not good is drawn hollow (`valid = "signal"`). A line or a place made `for` a set with no label is called by the row's name.
- **The example City weather follows Open-Meteo** with one call for all its cities, a live binding with validity, a comparison for each city and a map that says the model's and the measured value. `plant_historian` moves to live bindings.
- **Tools:** `edit_source` takes `about`, `set_about` and `clear`; `describe_scenario` lists `live_bindings`; `describe_source` shows what it is about.

Orchestration: what a device sends, through a rule and a workflow, to a delivered result, as one visible and testable chain. **Read Changed before you update:** workflows and rules written for earlier versions need moving.

### Added
- **Workflows and rules are entities.** `packages/<package>/<name>/<name>.workflow.yaml` and `<name>.rules.yaml`, named by their folder (`t.notify`, a rule `t.bath.Hot`); sinks are `<name>.sink.toml` files, and a transform is a TOML and TypeScript pair. The orchestration map (Map and Orchestration tabs, `describe_orchestration`) shows the whole chain, sources, rules, workflows and sinks, with each problem, its code and its fix; `explain` says why a node does not run.
- **Conditioning at the source.** A channel converts what the device sends with keys (`regex`, `bit`, `decimal`, `strip_unit`, `enum_map`, `timestamp`, `compute`, `offset`, `scale`, `plausible`) or names a transform; the raw value is kept beside the number, and a value that cannot be converted is marked bad with the step and the raw value said. MQTT, HTTP, Modbus, OPC UA numbers, Postgres, arrays and the number columns of rows. `try_conditioning`, `run_conditioning_tests` and `reconvert_raw` try it before it is trusted.
- **A message plane.** `[[message]]` in a source file keeps what is not one number: an MQTT topic, each answer of an HTTP source, the new rows of a table, or the events of an OPC UA node (`events = "i=2253"`, a subscription with an event filter). Messages are kept in order with their raw payload, batched into events (`io.platform.message.v1`), and a message whose transform throws is a dead letter that `replay_messages` puts through again after a fix. A rule can read a stream (`stream: <source>/<stream>`). `read_messages`; message limits are settings.
- **Test the chain before trusting it.** `replay_chain` replays the rules over a recording, a simulated scenario or the reconverted raw values, and makes a dry run of each workflow a firing would start; a saved `<name>.test.toml` chain test says what must fire and run, and `check_project` runs it. A person can switch a rule on only after it was replayed.
- **Traces.** A firing, a clearing or a holding back has a trace (the values it read, raw beside the number, the rule's hash) that names the event and leads to the run it started (`list_traces`, `get_trace`).
- **Composed workflows.** `run: workflow`, `platform.start_workflow` and `platform.map_workflow` (a list, a concurrency limit, results in order, a run tree); a workflow's contract and a form for its input; live queries whose input refreshes on a period (`io.platform.shadow.query.v1`) and a replay that sees the answers that were recorded.
- **Guarantees.** One DuckDB file for a volume (`.platform/orchestration.duckdb`) holds events, schedule state, runs, step outputs, switches, approvals and the message log; a state and the event that tells of it are one transaction, a send is an intent before and a receipt after (kept once however often it is resumed), and a resumed run makes neither an event nor a child run twice. A kill test (a failpoint at thirty moments) is in the gate.
- **Sims raise events.** `[[event]]` in an OPC UA or MQTT sim file (`at_s`, `every_s`, `count`, `source`, `severity`, `message`) raises an event on the sim's Server object or publishes it on a topic, so a chain can be tried with no plant.

### Changed
- **Old `workflows/` and `rules/` folders are not read, and nothing says so.** A workflow or a rule there stops running; move it to `packages/<package>/<name>/<name>.workflow.yaml` (or `.rules.yaml`). There is no migration. Approvals, the switches of rules and sinks and the runs of earlier versions are not carried over: approve and switch on again.
- **A live alarm's source is `/rules/<entity>/<alert>`**, as the documentation, the map and a replay say it. It used to carry the project name in front, so a workflow that filtered on the source of an alarm started in a replay and never live.
- **A project with only sources now keeps the messages of its streams** (it used to need a `packages/` folder).
- **The form of numbers of a block on the dashboard's Arrange stays open** when the run is drawn again (it was lost, with what was typed, whenever a late answer of the run redrew the dashboard).
- **A step inside a `for` loop makes what it makes once for each iteration.** An `emit` in a loop of three items made one event (the id of an event, the key of a delivery and the id of a start came from the run and the step, and the step is the same in each iteration), a `map_workflow` in a loop reused the children of the first iteration on a resume, and a delivery of an identical message in a loop was sent once.
- **`start_workflow` can no longer lose a start.** The worker wrote its start into the schedule's state, which the server reads, changes and writes back, so a start made meanwhile could be overwritten while the step had already answered `started: true`; it is kept under a key of its own.
- **A run that is going is found behind any number of newer runs** (the schedule looked at the newest 50): `overlap_key` kept one run for each key, and after a crash a long run is marked interrupted.
- **A message far into a long stream is found by its number** (a trace said it had left the log when a stream held more than 5000 messages).
- **A replayed dead letter that is the newest of its stream is emitted once** (it was emitted by the replay and again by the stream's next look).
- **`decimal` no longer takes every `.` for a thousands mark** (`12.5` was 125, and `45.2` on a channel whose mark is `,` was 452, both with good quality), and `NaN` and `inf` are bad values.
- **A job that has ended is no longer listed as running** by the status once the call that waited for it has been answered.
- **A chat that is being opened no longer takes back words typed in the box meanwhile.**
- **The tools, the page and every client give one answer.** The tools and the checks were written twice, once in JavaScript for the page and once in Rust for the server and the MCP server, and a fix made in one did not reach the other. There is now one implementation, in Rust: the page runs the same tools and checks as a client of the server, and its editors (Arrange, the dashboard's draft and forms, the Look panel, the live controls, the model and help editors, the moves and deletes of files) call the same Rust functions on the page itself, at once.
- **A tool called on the page after Stop no longer waits for ever.** Stop ended the worker that ran the page's tools as well as the run; the tools now run in a worker of their own, which Stop leaves alone, so a tool call and the runs the tools keep outlive a stopped run.
- **The dashboard Editor's "Also draw a chart for each signal" can be unticked** (the box was read from the file's whole numbers only, so `auto_charts = false` was never seen and the box came back ticked).
- **The page holds each file of a project once** (a project whose manifest named `packages` as its scenarios and its library listed the folder three times, and the catalogue showed each generated block three times).
- **`find_tools` finds the tool a word names first** (among the 234 tools of the server, "move" listed ten tools whose text says "remove" and not `move_file`).
- **Generate C on the page shows the job's steps as they come again.**
- **A block moved with the keyboard on Arrange keeps the focus on its grip when the run is drawn again** (on a busy machine the run is drawn twice after a change: the second drawing made the grips again and the next key went nowhere).
- **A save on Arrange no longer draws the run over a change made while it finished** (a save reads the project again, seconds on a busy machine; its late drawing made the grips again under the next change).
- **Two dashboard tables of one kind with the same `id` are refused** (`dashboard-id-duplicate`, by `check_project` and in the answer of `write_file`): a chart, table, map, 3-D view, scene, entity, control or fault is found by its id, so a copy that kept its id was changed in place of the other (Arrange, `move_block`, `edit_chart`, a series' `chart`).

### Removed
- **The browser-only mode.** The page needs the platform's server (`weavesim serve`): opened without one it says so on one screen. Projects kept in the browser (in the page or its storage) are no longer read; there is no export of them.
- **The JavaScript copies of the tools and checks**: the drawing of the page (the diagram, its motions, the dashboard's charts) and the page's own workspace are still JavaScript.

### Known issues
- **Deferred on purpose**: a kill test of the real process (the failpoint test is in the gate), dynamic `each` instances, a refresh of a live query when its table changes, conditioning of OPC UA arrays and strings, and the evaluation of the guide for models on one model only.

## [0.8.0] - 2026-12-02

An update of 0.7.0 (`weavesim update`). Projects of 0.7.0 open as they are. MCP clients: read **Changed** below.

### Added
- **An MCP client chooses the project while it works.** Started on the projects folder (what `weavesim mcp-config` mounts), the MCP server has no project at first; `list_projects` names them and the new tool `use_project` (name) makes every other tool work on one, and again to change. Before this the launcher's server took the whole folder for one project and no project of it could be worked on. A server started on one project works on it at once and can move to another of its volume. The tools that make projects (`create_project`, `copy_project`, `import_project`) make them in the volume (`<volume>/<name>`), also with none chosen, so a new setup can start from an empty folder; the other tools wait for a choice with `no-project` and say what to do.
- **The assistant can go into another project.** `use_project` (name) makes every tool of the assistant work on that project from then on, so it can make a project with `create_project` and work in it, or change project when you ask. The chat stays in the project where it was started, the page stays on the project you have open, and the chat says where the assistant works now. A fact for a project's knowledge is not written from another project.

### Changed
- **`weavesim mcp --workspace <folder>` works on a project or on a volume of projects.** A folder with a `platform.toml` is a project; a folder with `.platform` and no `platform.toml` (what the launcher mounts) is a volume; any other folder is refused at the start with a message that says so (exit code 2). `weavesim mcp-config` names no project: the client chooses with `use_project`. In a project of a volume, `create_project`, `copy_project` and `import_project` make a project beside it in the volume, as the page's New project does, not one inside the project's folder.

### Fixed
- **The documentation names the program and the MCP setup as they are.** The install page and the guide called the image and command `platform` in places (`platform rollback`, `platform job`, `platform live`); they are `weavesim`. The guide has a new section, "Connect an agent client (MCP)": the two ways (the launcher's `mcp-config` over standard input and output, and `/mcp/<project>` on the running server with its session token), read-only and the short tool list, why a client on another machine is refused, and what the usual errors mean.
- **A test that is killed no longer leaves its server running.** `weavesim serve` with `WEAVESIM_EXIT_WITH_PARENT=<pid>` ends as soon as the process `<pid>` that started it dies (Linux), so a timeout or a stopped test run leaves no `weavesim serve` behind.

### Known issues
- **The assistant needs a project open in the page.** A chat with no project at all (a volume with none) is not built; make the first project with New project in the page, or with an MCP client (`create_project`, then `use_project`).
- **A file saved in an editor may not be seen at once by the assistant's tools**; asking again finds it.
- **Some panels and status reports can lag behind the page** (timing issues under investigation; nothing is lost).

## [0.7.0] - 2026-12-01

An update of 0.6.0 (`weavesim update`). Projects of 0.6.0 open as they are: the dashboard keys added here are optional.

### Added
- **One time bar for a run.** Above the dashboard, whatever blocks it has: Play, steps, start, end, speed, loop and the moment drive every block together (the charts' cursor, the diagram, 3-D views and scenes, profile charts); the blocks' own players are gone. The shared page has it too. A run drawn again keeps its moment.
- **The diagram's details: below, beside or hidden, saved in the dashboard.** A switch on the diagram's bar, and a divider with a visible grip for their share of the cell (`[diagram] details` and `details_share`; the operation `set_diagram_details` for the page, the assistant and MCP). A diagram in a wide, low cell is as high as its cell.
- **Dashboards are chosen, deleted and assigned in the editor**: Delete... in the tree (or the Delete key) removes a dashboard, and *Shown in the runs of* says which scenarios show it.

### Changed
- **One dashboard component** draws the run, its full screen and the page of a shared link, so all three look the same (the shared page's diagram no longer shrinks when the pointer is on a box).
- **One way to open a scenario**: from the tree's scenario, dashboard or run, the Scenario list, Reload or a change from outside, a scenario is read, its diagram drawn and its dashboard laid out the same way (a dashboard chosen first in the tree showed no diagram, or the diagram of the scenario open before).
- **The run page is clearer**: the bars are named Simulate (Run, speed, Pause, Step) and Replay (Play, steps, slider); the dashboards' tabs are a group, with Diagram and Summary beside them; before a run a chart shows its title and signals and "no values yet: press Run"; the busy status says "working...".
- **Usability of the diagram bar, the dashboard editor, Build, the tree and Undo**: smaller fixes from a walk through every page.

### Fixed
- The known issue of 0.6.0 "a read-only database account cannot read a publication in a bucket" was the test's, not the platform's: a folder left from an earlier test run. Publishing to a bucket and reading it with a read-only account work.
- An open Add a component form, or a Remove pressed once, was wiped when the scenario was read again.
- Two quick changes in Arrange lost the first.
- Details placed beside the diagram were stacked under its cell, out of sight.

### Known issues
- **A file saved in an editor may not be seen at once by the assistant's tools**; asking again finds it.
- **Some panels and status reports can lag behind the page** (timing issues under investigation; nothing is lost).

## [0.6.0] - 2026-11-29

**A new start.** 0.6.0 is the first release from the new releases repository, [`weavesim/weavesim-release`](https://github.com/weavesim/weavesim-release). Install it fresh: there is no update to it from an earlier release, and the old releases repository is retired. Projects made with 0.5.0 or earlier are not supported: some of their files are in formats that changed (below) and are not converted. Start new projects, or copy their models and sources into a new one.

### Added
- **One shadow for several sources, started and shown by what is up**. A shadow file has `start = "any" | "all"` (the default is `"any"` for a shadow that reads more than one source): it starts when one source has a good value for every drive of it, and goes on as the others come and go. Each status of the shadow's stream and `shadow_status` has `sources`: what each source is doing (`good`, `partial` or `down`, since when, the input components it sets); the page draws every box of the diagram that depends on a source that is down dimmed and dashed with an "offline 14:03" badge and the source named on hover, dims the status chips of that source's signals with "(offline)", and tells it in red (the shared view does the same); the charts leave a gap for the time a source was away: the server writes the logged signals of an input component that no source feeds as missing values (in the stream, the overview and the recording), not as the last value held, and a box and a chip go on showing the last number the source gave; the drives of a source that is down keep the last good value. A viewer of a share link sees the same, with the sources called `source 1`, `source 2`. In the page the shadow form has a **Source** column and **Add a source...**, a **Start when** choice, and **Use in a scenario...** adds the source to the shadow that drives the scenario.

- **One shadow for several scenarios**. `[shadow] scenario` may be a list and an entry says which scenarios it is for (`scenario`, else all): one start makes one run for each scenario, each its own engine session over the same sources (the device is read once), with its own live view, dashboard and recording (`shadow_<name>_<scenario>`), and one stop ends them all. A scenario that cannot start does not stop the others: `start_shadow` answers `partly_started` and `failed` (scenario, code, message), `shadow_status` keeps it as a failed run, and the Live now strip shows it in red with **Put away**. `check_shadow` checks each scenario against its own entries and names the scenario in a problem (`scenario-unused`, `scenario-twice`, `scenario-unknown`); `save_shadow` takes `more_scenarios` and `scenarios` on an entry; the streams take `scenario=`. In the page the shadow form has **Also feed another scenario...** and a **For** column.
- **Build a scenario from the page.** In a scenario's About tab: Add a component (any group or model, its ports wired by a suggestion you can change; `suggest_wiring`), Remove, Make another like it (a second machine wired the same way), and attach any component to a source. The assistant and MCP use the same tools.
- **Analysis, Archive and backends on the page**. A Data tab lists the datasets with filters and opens each one; the archive's summary is a coverage chart (a row per channel, good, stale, bad and missing, the recorder's gaps hatched); backends publish to a folder or a bucket and are tested against a real PostgreSQL with pg_duckdb.
- **A New dialog for every kind of thing**, in four groups (Build, Run, Connect, Look and data): a JavaScript model, a dashboard, a sink, a rule, a source, a shadow, a simulated device, a workflow and a dataset are all made from it. Scenario pages are simpler, and the Map shows how a project fits together.
- **The dashboard is a real grid.** A block has a start row and column and a size in columns and 60 px rows; blank cells are allowed and overlaps are refused. The diagram and the controls are blocks. **Arrange** drags and resizes blocks on the run itself, which is the picture of the dashboard; the editor is a resizable column beside the run. Changes are a draft: a bar says how many are not saved, with Save (one History step), Undo and Cancel, and a block put on taken cells pushes the others down.
- **A dashboard is laid out before any run**: its blocks, titles, empty axes, diagram, controls and 3-D views are drawn from the file with no values, so a long scenario can be arranged before it has run.
- **A scenario can be drawn with several views**: `[run] dashboard` is a list of dashboard files.
- **The project tree is the project's real folders**, with a By kind arrangement (3-D assets, meshes and notes included) and Rename or move, Duplicate and Delete on every file (`move_file`, `duplicate_file`, `delete_file`).
- **Every command says what it takes**: `weavesim <command> --help` prints its flags and stops, and a flag a command does not take is refused with the command's name.
- **The test gate shows its progress**: a line when each job starts and ends, with its time.

### Changed
- **File formats that changed, with no conversion** (why older projects are not supported): `[run] dashboard` must be a list (`dashboard = ["main"]`); a sink is only `<name>.sink.toml` in a folder of the same name under `packages/` (`.platform/sinks.toml` is no longer read); a dashboard block is placed on the grid by its start `row` and `col` and its size `span` (columns) and `rowspan` (rows).
- **The release site moved** to `https://raw.githubusercontent.com/weavesim/weavesim-release/pages`. 0.6.0 checks there for newer releases.
- **Builders and analysis tools run on a worker thread** (`edit_scenario`, `describe_assembly`, `run_backtest`, `profile_run`), never on the server's writer, so the page stays responsive while they work.
- **Usability**: editors fit the window, the Models page starts wider, long paths wrap, and the dashboard editor never squeezes the run or covers the assistant.
- **`start_shadow` refuses a second shadow on a scenario that another shadow is running on** (`scenario-has-shadow`, naming the shadow that runs): a shadow owns one engine session, so a second one would be a separate run that sees only its own sources. A scenario fed by several sources has one shadow whose `[[live]]` entries each name their `source`. (A drive of a source that is not up yet keeps the scenario's own value, said in red, when `start = "any"`).

### Known issues
- **A read-only database account cannot read a publication in a bucket.** Through PostgreSQL with pg_duckdb, the read-only account's query of a file published to an S3 bucket finds no files. Publishing to a folder, and a superuser account, work.
- **A file saved in an editor may not be seen at once by the assistant's tools.** Right after a save, a tool can answer `file-missing` for that file; asking again finds it.
- **Some panels and status reports can lag behind the page.** In the automated tests, a Workflows panel was once not shown within 30 s, and the server's busy report once named an ordinary page request. These are timing issues, under investigation; nothing is lost when they happen.
