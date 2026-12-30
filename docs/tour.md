# A tour of weavesim

Weavesim is a workbench for modelling and simulating systems, and it runs on your own machine. The systems are often physical (a tank, a chiller, a battery charger, a solar pump), but anything that produces numbers over time can be modelled, and the numbers can come from anywhere: a sensor, a database, a web service such as a weather forecast, a feed of ships. You describe a system, simulate it, compare it with what really happened, and put the same model to work beside live data. You use it from a browser, from an AI assistant built into the page, or from a terminal agent such as Claude Code. Everything you make is a plain file in a folder.

This page is the five-minute version. The full guide, with pictures and worked examples, is inside the product behind the **?** button, so it always matches the version you run. To install, see [install.md](install.md).

## The idea in one picture

```
  models ---------+
  (Modelica, C,   |
   events)        |
                  +--> scenario --> run --> dashboard
  inputs ---------+     (what is      |     (charts, diagram,
  (replayed data,        wired to     |      3-D views, maps)
   live values)          what)        |
                                      +--> compare with a recording,
                                           fit the settings to it

  device or service --> source file --> live values --> shadow
  (Modbus, MQTT, OPC UA,                 with their      the model runs beside the real
   web services, files, ...)             quality         thing, read only, and raises an
                                                         alarm when they drift apart
```

A **model** says what a part of the system is. A **scenario** puts models together and says what drives them. A **run** is one simulation of a scenario. A **dashboard** is what you see of it. The lower half is the same model meeting live data.

## 1. Describe a part of the system

A model is Modelica, the standard language for physical systems. Every quantity has a unit, and weavesim refuses a model that does not say what its numbers are.

```modelica check=modelica name=lag
// A first-order lag: the output x follows the input u with the time constant tau.
model Lag "First-order lag"
  parameter Real tau(unit = "s", min = 0.001) = 10 "time constant";
  input Real u(unit = "1", nominal = 1) "input";
  Real x(unit = "1", start = 0, fixed = true) "output";
equation
  tau * der(x) = u - x;
  annotation(experiment(StopTime = 60, Interval = 0.1));
end Lag;
```

A model can also be a component written in C. Each model has a saved test next to it, and the page checks it as you type.

## 2. Put models together and run them

A scenario names the components, what drives them, and what to log.

```toml check=scenario name=lag_step
# A first-order lag driven by a step of its input: the output climbs to the input in a few time constants.
# What to look at: x rises to about 0.63 after one time constant (10 s) and to 0.95 after three.
[run]
duration_s = 60
base_tick_ms = 100

[component.drive]             # what drives the model: a table played back
kind = "replay"
[component.drive.channels.u]
time_s = [0, 5]
value = [0.0, 1.0]
mode = "hold"

[component.lag]
kind = "modelica"
model = "lag"
period_ms = 100
[component.lag.in]
u = { signal = "drive.u", unit = "1" }
[component.lag.out]
x = { variable = "x", unit = "1" }

[[log]]
name = "lag"
period_ms = 500
signals = ["drive.u", "lag.x"]
```

```
  drive.u --> [ lag ] --> lag.x          one connection per line of [component.lag.in]
  (replay)    Modelica      |
                            +--> logged every 500 ms
```

You can change a setting while the run is going and watch the curves answer. Large models, arrays and meshes work too, and a 3-D view can show a field turning in space.

### Things that happen at moments

Not everything changes all the time. A customer arrives, a machine breaks down, a payment crosses a network. An **event model** keeps things with numbers in tables, or on a **network** of nodes and links, and a short script in TypeScript says what each kind of event does to them:

```ts
export const on: Handlers = {
  breakdown(e, m) {
    e.machine.broken = true;
    m.schedule(m.param.repair_h * 3600, "repaired", { machine: e.machine });
  },
  repaired(e) { e.machine.broken = false; },
};
```

An event is done whole or not at all: when a limit or a check of yours is broken, everything it changed is undone. For the best way through a network you write only the rule (when a link can be used, and what the number is after it), and weavesim searches. Such a model runs beside Modelica ones: machines that wear out in one, the crew that repairs them in the other.

You say what must be so in every case ("nothing is lost"), and weavesim makes up hundreds of cases and shows the smallest one in which it is not. That works for every kind of model.

## 3. Look at it

The run page draws the charts, a diagram of the components with their values, and a summary. A dashboard file says what goes where on a grid of cells, and you can arrange it by dragging.

```
  +---------------------------+---------------+
  | chart: input and output   | summary:      |
  |   ____---                 |  rise time    |
  |  /                        |  final value  |
  +-------------+-------------+---------------+
  | diagram of the components | 3-D view, map |
  +-------------+-------------+---------------+
```

A run of an event model has more to show than curves: the network with what each link still holds, every event one after the other with its way and the reason when it was refused, and charts over the rows (how things are spread, two numbers against each other, who has the most). A **story** puts a few of these in order, each with a sentence whose numbers come from the run.

Runs can be compared side by side, and a dashboard can be shared as a read-only link (live, when it shows a shadow).

## 4. Compare with reality

Give weavesim a recording of the real system (a CSV file) and it runs the simulation over the same time and says how far apart they are. It can then **fit** the settings, a table, or a small dynamic model to the recording.

## 5. Choose, and look ahead

A **study** runs a scenario many times to answer a question: which settings are the best within your limits, do the limits always hold, what does more of one thing cost of another. It can also choose *some of many*, such as which nodes of a network to connect to within a budget. The choice is tested on data it was not made on, and when the difference may be luck the study says so.

A **forecast** says what is likely to come, from what was recorded: a line, a band that says how unsure it is, and possible futures. Weavesim tries several methods on the past and says when none is better than a simple rule. A scenario can run on a forecast, and a study can choose on one.

```
  recording --> forecast --> many futures --> study --> a choice, tested on what really came
```

The examples that come with weavesim have both: how many copies of a service are needed tomorrow, and which channels a new node of a payment network should open, and how much incoming capacity it should buy.

## 6. Run beside live data

A **source file** describes what a device or a service sends: its channels, addresses, types and units. It holds nothing about the network or any secret. Weavesim reads Modbus TCP, MQTT, OPC UA, web services, Postgres and files, shows each value with its quality, and records it.

A source need not be a machine. One of the examples that come with weavesim reads the temperature of eight cities from a weather forecast service and draws them on a world map beside the model's own numbers; another shows ships that come and go from a feed of position reports, one row for each ship.

```toml check=source name=tank_level
[source]
name = "tank_level"
protocol = "modbus_tcp"
description = "The level of the tank, read from its transmitter over Modbus."
poll_ms = 1000
timeout_ms = 3000

[modbus]
unit = 1
address_base = 1

[[channel]]
name = "level"
unit = "m"
description = "Level of the tank in metres."
address = { kind = "input", register = 1, type = "float32" }
```

A **shadow** runs a scenario beside the real thing in real time and compares what the model says with what the source reads. It only reads, and a difference that lasts raises an alarm.

```toml check=shadow name=tank_level
[shadow]
scenario = "packages/starter/tank_filling/tank_filling.scenario.toml"
alarm_for_s = 60

[[live]]
channel = "level"
compare = "tank.level"
unit = "m"
tol = 0.05
on_stale = "missing"
```

```
  tank (real) --Modbus--> level ----------+
                                          +--> difference > 0.05 m for 60 s --> alarm
  tank (model, same time) --> tank.level -+
```

No device to hand? A **simulated device** is a device described in a file that weavesim starts on your machine and reads like a real one. You can make it fail on request to see how your setup behaves.

## 7. Let an assistant or an agent do the work

The page has an **assistant**: you say what you want in plain words ("a tank with an outflow valve and a scenario that fills it"), and it builds, checks, runs and explains using weavesim's own tools. It talks to a model you choose (a local server such as Ollama, or the OpenAI API, or your own Claude Code), and nothing is sent anywhere until you choose.

The same tools are an **MCP server**, so a terminal agent can work on your projects too:

```
  weavesim mcp-config        prints the configuration to give your client
```

The agent lists your projects, picks one with `use_project`, and every tool then works on it. It runs as you, with no network.

## 8. Let it run by itself

**Workflows** are lists of steps that run on a schedule or when an event comes: check a project, back-test a recording, query an archive, send a result. **Rules** watch live values and raise an event when a condition has held for a while, and must be replayed over a recording before they can be switched on. Results go to **sinks** you declare (a file, a web address, an email server, a database table, an MQTT topic). Anything that sends or writes waits for a person to approve it, and writing to a plant needs an explicit authorisation.

Recordings and imported files are kept as **datasets** you can inspect, ask questions of in SQL, and use to test a model or a shadow.

## 9. From model to controller code

A controller written in Modelica can be turned into C for a microcontroller, or into IEC 61131-3 Structured Text for a PLC, from the same source that you simulated. The generator, the compilers and the PLC tools it needs are in a second image: start it with the `--tools` option of the launcher.

## It is all plain files

A project is a folder. Nothing needs a Save button, and Undo, Redo and a full History cover every change, whether you, the assistant or an agent made it.

```
  my_project/
    platform.toml                     the project
    packages/starter/
      lag/lag.mo  lag.model.toml      the model, and what weavesim needs beside it
      lag/lag.test.toml  lag.help.toml   its saved test and its plain-words help
      lag_step/lag_step.scenario.toml    a scenario
    diagrams/   dashboard/            how it looks
    sources/    sims/                 devices to read, and devices to pretend
    resources/recordings/             what the real system did
```

## Try it

You need a Linux machine with an x86-64 processor, with Docker or Podman. On Windows, run it inside WSL 2, which is Linux (not tried yet). The README has the install commands. Nothing else is supported yet: there are no arm64 images (so no Apple-silicon Mac and no arm server), and macOS has not been tried. The first `weavesim update` builds the platform on your machine and `weavesim up` starts it and prints the address. The examples that come with weavesim are copied into your projects folder the first time it starts, and **New project**, **Starter** makes a small tank model that runs on the first click.

Weavesim is an early release: only Linux on x86-64 has been tried, with Docker, and by hand with Podman.
