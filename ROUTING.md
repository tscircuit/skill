# Recovering from incomplete routing

Run `tsci build [file] --autorouter-debug` on the board TSX and read the first routing error.

## Find the first failure

- **Routing skipped** — Fix placement or trace-length errors first. If preflight skipped more than 50 remaining connections, split them into smaller phases.
- **A phase threw an exception** — Rerun with `--autorouter-dump-srj failed` to capture its input and error. Check the reported cause before changing the layout.
- **A connection is blocked** — Compare `dist/autorouter-debug/placement-unrouted.png` with the completed `phase-N-routed.png` images. Check clearance around pads and keepouts. If other routes block the connection, route it first.
- **A connection is missing** — Check for `routeRemaining={false}` or an omitted phase assignment. Give the connection a phase or [route that trace by hand with `pcbPath`](./elements/trace.md#manual-routing-with-pcbpath).
- **An existing route violates clearance** — Adjust its manual path or use a later phase such as `<autoroutingphase phaseIndex={1} reroute connection="R1.pin2" />` for a connection routed in phase 0. `reroute` only works on existing routes.

## Route in smaller passes

Add these as board children alongside the existing traces. Replace the selectors with one endpoint of each connection. Later passes route around earlier ones.

```tsx
<autoroutingphase phaseIndex={0} connection="R1.pin2" />
<autoroutingphase phaseIndex={1} connection="R3.pin2" />
```

For a whole net, set `routingPhaseIndex` on the net, e.g. `<net name="GND" routingPhaseIndex={0} />`. To test just the explicit phases, temporarily set `routeRemaining={false}` on the board. Expect errors for any connections left open.

## Keep a completed phase

If the current build prints `Saved autorouting paths to` for phase 0, copy that JSON out of `.tscircuit/autorouting-artifacts/` into the project as `saved.json`. Import it and update the existing phase.

```tsx
import type { FanoutTracePath } from "@tscircuit/props"
import savedPaths from "./saved.json"

// Inside the board
<autoroutingphase
  phaseIndex={0}
  connection="R1.pin2"
  pcbTracePaths={savedPaths as FanoutTracePath[]}
/>
```

Keep the original phase selectors and settings. Regenerate the paths if the endpoints move or the connections change. See the [working example](https://docs.tscircuit.com/elements/autoroutingphase#reuse-a-completed-phase).

Restore remaining routing after debugging. Run a full `tsci build [file]`, then `tsci check shorts [file]` and `tsci check pcb-style [file]`. Verify every required connection is routed and resolve outstanding DRC errors.
