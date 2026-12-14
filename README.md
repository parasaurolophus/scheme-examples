Copyright © 2026 Kirk Rader

# Scheme Examples

Scheme coding examples

> ...conditionals, procedure calls, and continuations are the only control
> operations provided by Scheme. Looping is accomplished by tail-recursive
> procedure calls, and support for exception handling and “gotos” is provided by
> continuations.
>
> _Representing Control in the Presence of First-Class Continuations_, Dybvig &
> Hieb, 1990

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

Efficient, dynamic data structures implemented entirely using `cons` cells.

### First In, First Out Queue

- [fifo.scm](./fifo.scm)
- [fifo-example.scm](./fifo-example.scm)
- [fifo-test.scm](./fifo-test.scm)

### Last In, First Out Queue

- [lifo.scm](./lifo.scm)
- [lifo-example.scm](./lifo-example.scm)
- [lifo-test.scm](./lifo-test.scm)

## Tail-Call Optimization

Implementation of classic recursive algorithms using tail-calls.

### Tail-Recursive Factorial Function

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

### Tail-Recursive Fibonacci Function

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

Non-trivial, non-sequential flow-of-control constructs using first-class
continuations.

### Round-Robin, Cooperative Multitasking Using First-Class Continuations

- [tasks.scm](./tasks.scm)
- [tasks-example.scm](./tasks-example.scm)
- [tasks-test.scm](./tasks-test.scm)

### Dybvig & Hieb, 1988

For posterity, D&H's classic implemetation of Haynes & Friedman's _engine_
construct using Scheme's first-class continuations.

- [engines.scm](./engines.scm)
- [engines-example.scm](./engines-example.scm)
- [engines-test.scm](./engines-test.scm)

## Continuation Passing Style

Over the course of the last half century, Continuation Passing Style has become
a staple of programming language theorists and compiler designers. But it all
started with Scheme in the 1970's.

### A Macro Allowing Any Scheme Procedure to be Invoked in CPS

```scheme
(load "cps.scm")

(cps + 1 2 3 (lambda (sum) sum))

; returns 6
```

- [cps.scm](./cps.scm)
- [cps-example.scm](./cps-example.scm)
- [cps-test.scm](./cps-test.scm)

### Tail-recursive factorial Re-Implemented in CPS

Same as [above](#tail-recursive-factorial-function) but implemented using
Continuation Passing Style.

- [cps-factorial.scm](./cps-factorial.scm)
- [cps-factorial-example.scm](./cps-factorial-example.scm)
- [cps-factorial-test.scm](./cps-factorial-test.scm)

[CHICKEN]: https://wiki.call-cc.org/
[Racket]: https://racket-lang.org/
