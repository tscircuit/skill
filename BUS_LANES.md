# Route buses with Bus Lanes

Use Bus Lanes for a group of signals that should follow the same PCB corridor,
such as a parallel memory data byte or an RGB display data bus. If ordinary
routing leaves a cluster of signals blocked, check the schematic or netlist for
a shared interface. For example, `D0`–`D7` between a controller and its memory
are a candidate. Confirm which pins belong to the group and their bit order
against the pinouts. Check the actual functions of numbered GPIOs before
grouping them.

## Declare the bus and route it first

1. Name each existing `<trace />` and list the member names in
   `connections` on `<bus />`. Keep the pin-to-pin connections from the
   schematic.
2. Assign the bus to a phase with `routingPhaseIndex`. Use the same
   `phaseIndex` on an `<autoroutingphase autorouter="bus_lanes" />`.
3. Leave the other connections unassigned to that phase. The board autorouter
   handles them afterward with the completed bus copper held fixed.

This routing example uses two generic SOIC footprints.

```tsx
export default () => (
  <board width={24} height={14}>
    <chip
      name="U1"
      footprint="soic8"
      pcbX={-7}
      pinLabels={{ pin5: "D0", pin6: "D1", pin7: "EN" }}
    />
    <chip
      name="U2"
      footprint="soic8"
      pcbX={7}
      pinLabels={{ pin4: "D0", pin3: "D1", pin2: "EN" }}
    />

    <trace name="DATA0" from="U1.D0" to="U2.D0" />
    <trace name="DATA1" from="U1.D1" to="U2.D1" />
    <trace name="ENABLE" from="U1.EN" to="U2.EN" />

    <autoroutingphase phaseIndex={0} autorouter="bus_lanes" />
    <bus name="DATA" connections={["DATA0", "DATA1"]} routingPhaseIndex={0} />
  </board>
)
```

Bus Lanes routes `DATA0` and `DATA1`. The next pass routes `ENABLE`. The
default preflight skips the implicit remaining phase when more than 50
connections remain. Set `routeRemaining={true}` to run it in that case. Set
`routeRemaining={false}` while inspecting just the explicit phases, and expect
unrouted connections until you enable the remaining pass.

A phase can also select existing connections through its own `connections`
prop using a port at either endpoint, such as `"U1.D0"`. See the
[autorouting phase reference](https://docs.tscircuit.com/elements/autoroutingphase#route-specific-connections-first)
for selector syntax.

## Layers, fanouts, and constraints

- Use `pcbAllowedLayers` on `<bus />` when the design constrains the signal
  layer. Unrouted component pads can receive local dogbones to reach an allowed
  layer. Saved fanout copper stays fixed. Give corresponding fanout exits a
  shared routing layer and an order that allows a crossing-free route.
  [Saved fanout trace paths](./SAVED_FANOUT_PATHS.md)
- Set `pcbTraceWidth` and `maxLengthSkew` on `<bus />` when the interface
  specifies them. Declare coupled traces with `<differentialpair />` and set
  their `pcbTraceGap` and `maxLengthSkew` as required.
  [Bus props](https://docs.tscircuit.com/elements/bus)

## Check the handoff

Use `tsci build [file] --autorouter-debug` to compare the bus phase and
the completed PCB. If the bus phase fails, check the endpoint order, exit
layers, and routing space. If the later pass fails, look for fixed bus copper
blocking access to other pads. Adjust placement or fanout to leave room and
rebuild. Check connectivity, clearance, shorts, and length skew before export.
Validate timing and impedance separately for high-speed interfaces.

[Walkthrough with both PCB previews and TSX](https://docs.tscircuit.com/guides/tscircuit-essentials/routing-buses)
