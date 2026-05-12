# Ireland VM Latency Monitor Anchor

<a id="ireland-vm-latency-monitor-anchor"></a>
<a id="ireland-vm-latency"></a>
<a id="87ms-window-validation"></a>

## Purpose

Use this anchor when analyzing the Ireland VM, Coinbase lead/lag, Polymarket update timing, clock sync, and the claimed 87 ms latency window.

## Mandatory checks

- Distinguish exchange event time, VM receive time, processing time, order submission time, and Polymarket observed update time.
- Verify clock sync with NTP/chrony/system evidence.
- Report p50, p90, p99, worst case, sample count, and date range.
- Treat the 87 ms window as a hypothesis until reproduced from raw logs.
- Confirm actionability after order submission latency and safety margin.

## Required evidence format

```markdown
## Ireland VM Latency Finding
- Log paths:
- Time range:
- Sample count:
- Clock sync evidence:
- Latency distribution:
- Actionability:
- Unknowns:
```
