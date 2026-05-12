# Polymarket Orderbook Primitives Anchor

<a id="polymarket-orderbook-primitives"></a>
<a id="orderbook-primitives-anchor"></a>
<a id="clob-execution-anchor"></a>

## Purpose

Use this anchor when reasoning about Polymarket order books, CLOB execution, queue position, spreads, fills, cancels, depth, and executable edge.

## Core primitives

- Best bid / best ask / spread.
- Market id, condition id, token id, outcome side.
- Depth by price level and executable size.
- Queue position and maker/taker assumptions.
- Partial fills, cancel latency, replacement orders.
- Stale-book risk and adverse selection.

## Required checks

- Use executable prices, not midpoint prices.
- Include fees, slippage, and partial-fill risk.
- Confirm market/token mapping before any strategy claim.
- Attribute realized PnL to actual fills, not theoretical book state.

## Required output

```markdown
## Orderbook Primitive Check
- Market/token identifiers:
- Book timestamp/source:
- Executable bid/ask/depth:
- Fill/cancel assumptions:
- Net edge after costs:
- Unknowns:
```
