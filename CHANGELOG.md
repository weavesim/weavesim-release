# Changelog

What each release of the platform brings. The newest is first.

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
