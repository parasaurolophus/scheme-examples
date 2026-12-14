Copyright © 2026 Kirk Rader

# Scheme Examples

Scheme coding examples

Note: these examples were created and tested using [CHICKEN] 6,
meaning that they are basically R<sup>5</sup>RS source code with a
dash of R<sup>7</sup>RS semantics under the covers. They will need a
little tweaking to run in other Scheme dialects. E.g. the easiest way
to run these in [Racket] would be to:

1. Add a `#lang r5rs` line at the top of each file.
2. Replace the various `import` forms with corresponding `#%require`
   forms, e.g.:

        #lang r5rs

        ; (import srfi-64)
        (#%require srfi/64)

## Data Structures

First In, First Out queue:

- [fifo.scm](./fifo.scm)
- [fifo-example.scm](./fifo-example.scm)
- [fifo-test.scm](./fifo-test.scm)

Last In, First Out queue:

- [lifo.scm](./lifo.scm)
- [lifo-example.scm](./lifo-example.scm)
- [lifo-test.scm](./lifo-test.scm)

## Tail Recursion

$$
\begin{align*}
n! & = f(n, \ 1) \\
\text{where} \ f(x, \  a) & =
\begin{cases}
a, & \text{if} \ x < 2 \\
f(x - 1, \ x \times a), & \text{otherwise}
\end{cases}
\end{align*}
$$

- [factorial.scm](./factorial.scm)
- [factorial-example.scm](./factorial-example.scm)
- [factorial-test.scm](./factorial-test.scm)

$$
\begin{align*}
\mathop{fibonacci}(n) & = \mathop{fib}(n, \ 0, \ 1) \\
\text{where} \ \mathop{fib}(x, \ a_0, \ a_1) & =
\begin{cases}
a_0, & \text{if} \ x < 1 \\
a_1, & \text{if} \ x = 1 \\
\mathop{fib}(x - 1, \ a_1, \ a_0 + a_1), & \text{otherwise}
\end{cases}
\end{align*}
$$

- [fibonacci.scm](./fibonacci.scm)
- [fibonacci-example.scm](./fibonacci-example.scm)
- [fibonacci-test.scm](./fibonacci-test.scm)

## Concurrency from Continuations

Round-robin, cooperative multitasking using first-class continuations:

- [tasks.scm](./tasks.scm)
- [tasks-example.scm](./tasks-example.scm)
- [tasks-test.scm](./tasks-test.scm)

Dybvig & Hieb, 1988:

- [engines.scm](./engines.scm)
- [engines-example.scm](./engines-example.scm)
- [engines-test.scm](./engines-test.scm)

## Continuation Passing Style

A macro allowing any Scheme procedure to be invoked in CPS:

- [cps.scm](./cps.scm)
- [cps-test.scm](./cps-test.scm)

Tail-recursive factorial, as shown above, re-implemented in CPS:

- [cps-factorial.scm](./cps-factorial.scm)
- [cps-factorial-example.scm](./cps-factorial-example.scm)
- [cps-factorial-test.scm](./cps-factorial-test.scm)

[CHICKEN]: https://wiki.call-cc.org/
[Racket]: https://racket-lang.org/
