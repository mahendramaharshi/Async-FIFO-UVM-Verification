# Verification plan
Use two active UVM agents, a queue-based scoreboard, interface assertions and functional coverage. Check accepted data and ordering, capacity boundaries, threshold transitions, rejected operations, reset recovery and clock ratio stress. See test_plan.md for stimulus.

Exit criteria (proposed): all intended tests complete, no unexpected errors, accepted data matches, no unexplained pending entries, and reachable coverage bins hit. CDC simulation does not prove metastability safety; structural CDC analysis is separate.

Current gaps: force flags are not enabled in the error test; reset events do not reach the scoreboard; thresholds are not independently predicted; scoreboard can report pass with zero comparisons or leftover entries. Resolve these before signoff.
