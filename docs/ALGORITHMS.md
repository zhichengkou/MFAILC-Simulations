# Algorithm notes

## Nonlinear plant

For the first 50 time steps, the simulated plant is

```text
y_k(t+1) = y_k(t)/(1+y_k(t)^2) + u_k(t)^3 + d_k(t).
```

For later time steps, the code uses the time-varying nonlinear model retained
from the thesis simulations. It is implemented in `+mfailc/simulatePlant.m` so
all controllers use exactly the same plant.

## Pseudo-partial derivative estimate

MFAILC estimates the local iteration-domain input-output relationship using

```text
phi_k = phi_(k-1) + eta*Delta_u/(mu+Delta_u^2)
        *(Delta_y-phi_(k-1)*Delta_u).
```

The high-order version blends the three preceding estimates using configurable
weights. The defaults are `[0.4, 0.2, 0.2]`, matching one of the final thesis
comparison scripts.

The estimate is reset when its magnitude is too small or its sign differs from
the configured initial control direction. This makes the reset condition
explicit and avoids treating every negative value as numerically small.

## Control update

For both model-free methods,

```text
u_k(t) = u_(k-1)(t)
         + g_k*rho*phi_k(t)/(lambda+phi_k(t)^2)*e_(k-1)(t+1),
```

where `g_k` is configured by `learningGain` and `learningGainDecay`.

## Test-based candidate acceptance

The `tb-*` variants evaluate a candidate trial. The candidate is accepted when
its RMS error improves the best accepted RMS error by at least
`testThreshold`; otherwise, the preceding accepted control input is retained.
The result structure reports `updateAccepted` and `acceptanceRate`.

This is the test-based update-decision mechanism used for the nonlinear
example. It is intentionally distinguished from an event-triggered historical
data pool.

## Packet dropout

`+mfiic/run.m` models independent Bernoulli transmission masks in the control
and feedback channels. Failed control packets use the previously applied value;
failed feedback packets retain the previous learned command. Both methods in
the comparison receive identical masks and noise realizations.

The frequency-domain update skips bins whose output magnitude is below
`divisionTolerance`, avoiding unstable division by a numerically near-zero
value.

The current MFIIC example uses event-based command retention. It does not yet
reproduce the full event-triggered data-pool estimator described on the project
website; this limitation is stated in the README.

## Error metrics

For trial `k`, the implementation reports

```text
RMS(k) = sqrt(mean(e_k(t)^2)),
MAX(k) = max(abs(e_k(t))).
```

For varying-length trials, only active samples contribute to these metrics.

The code also reports the RMS control-input update

```text
DeltaU_RMS(k) = sqrt(mean((u_k(t)-u_(k-1)(t))^2))
```

and the first iteration at which RMS tracking error is no greater than
`targetRmsError`.
