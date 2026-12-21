Copyright © 2026 Kirk Rader

# Scheme Examples

Scheme coding examples

> ...conditionals, procedure calls, and continuations are the only
> control operations provided by Scheme. Looping is accomplished by
> tail-recursive procedure calls, and support for exception handling
> and “gotos” is provided by continuations.
>
> _Representing Control in the Presence of First-Class Continuations_,
> Dybvig & Hieb, 1990

**Note:** these examples were created and tested using [CHICKEN 6],
meaning that they are basically R⁵RS with a dash of R⁷RS semantics
under the covers. They may need a little tweaking to run in other
Scheme dialects. E.g. the easiest way to run these in [Racket] would
be to:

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

- [run-tasks.scm](./run-tasks.scm)
- [run-tasks-example.scm](./run-tasks-example.scm)
- [run-tasks-test.scm](./run-tasks-test.scm)

### Run Tasks Until One returns Non-False

- [first-true.scm](./first-true.scm)
- [first-true-example.scm](./first-true-example.scm)
- [first-true-test.scm](./first-true-test.scm)

### Concurrent Or

Like the built-in `or` operator, but with parameterized `task-yield`
and `enqueue-task` variables bound so that expressions can interleave
their execution as tasks (see `first-true`).

- [concurrent-or.scm](./concurrent-or.scm)
- [concurrent-or-example.scm](./concurrent-or-example.scm)
- [concurrent-or-test.scm](./concurrent-or-test.scm)

### Dybvig & Hieb, 1988

For posterity, D&H's classic implemetation of Haynes & Friedman's
_engine_ construct using Scheme's first-class continuations.

- [engines.scm](./engines.scm)
- [engines-example.scm](./engines-example.scm)
- [engines-test.scm](./engines-test.scm)

## Continuation Passing Style

_Note that the phrase "Continuation Passing Style" (CPS) refers to a
coding style that is not directly related to Scheme's first-class
continuations nor is it even specific to Scheme (though Scheme has all
the features required of any language to make CPS practical). The
basic principle of continuation passing style is always to pass as a
parameter the location where execution should continue after a called
procedure completes rather than relying on the implicit
return-to-caller behavior of the direct calling style built into most
programming languages, including Scheme. While CPS has become a staple
of programming language theorists and compiler designers, it is rarely
used in real-world programs for good reason, as can be seen from the
following examples. That said, CPS can be viewed as the ultimate
apotheosis of the functional programming style where every aspect of a
program's semantics, including each procedure's "return" value, is
represented as parameters explicitly passed between composed
functions._

### A Macro Allowing Any Scheme Procedure to be Invoked in CPS

For example:

```scheme
(cps + 1 2 3 (lambda (sum) sum))
```

expands to:

```scheme
((lambda (sum) sum) (+ 1 2 3))
```

- [cps.scm](./cps.scm)
- [cps-example.scm](./cps-example.scm)
- [cps-test.scm](./cps-test.scm)

### Tail-recursive Functions Re-Implemented in CPS

Same as previous [tail-recursive
factorial](#tail-recursive-factorial-function) but implemented using
Continuation Passing Style.

- [cps-factorial.scm](./cps-factorial.scm)
- [cps-factorial-example.scm](./cps-factorial-example.scm)
- [cps-factorial-test.scm](./cps-factorial-test.scm)

Same as previous [tail-recursive
fibonacci](#tail-recursive-fibonacci-function) but implemented using
Continuation Passing Style.

- [cps-fibonacci.scm](./cps-fibonacci.scm)
- [cps-fibonacci-example.scm](./cps-fibonacci-example.scm)
- [cps-fibonacci-test.scm](./cps-fibonacci-test.scm)

[CHICKEN 6]: https://wiki.call-cc.org/
[Racket]: https://racket-lang.org/
