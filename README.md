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

- [data-structures.scm](./data-structures.scm)
- [data-structures-examples.scm](./data-structures-examples.scm)
- [data-structures-tests.scm](./data-structures-tests.scm)

### FIFO Queue

```scheme
(let ((fifo (make-fifo 1 2 3)))
    (let loop ((empty? (fifo-empty? fifo)))
        (cond
            (empty? #f)
            (else
                (display (fifo-dequeue fifo))
                (newline)
                (loop (fifo-empty? fifo))))))
```

Produces the following output:

```
1
2
3
```

and returns `#f`.

### LIFO Queue

```scheme
(let ((lifo (make-lifo 1 2 3)))
    (let loop ((empty? (lifo-empty? lifo)))
        (cond
            (empty? #f)
            (else
                (display (lifo-dequeue lifo))
                (newline)
                (loop (lifo-empty? lifo))))))
```

Produces the following output:

```
3
2
1
```

and returns `#f`.

## Tail-Call Optimization

Implementation of classic recursive algorithms using tail-calls.

- [tail-recursion.scm](./tail-recursion.scm)
- [tail-recursion-examples.scm](./tail-recursion-examples.scm)
- [tail-recursion-tests.scm](./tail-recursion-tests.scm)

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

```scheme
(factorial 3) ; -> 6
```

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

```scheme
(fibonacci 7) ; -> 13
```

## Concurrency from Continuations

Non-trivial, non-sequential flow-of-control constructs using first-class
continuations.

- [concurrency.scm](./concurrency.scm)
- [concurrency-examples.scm](./concurrency-examples.scm)
- [concurrency-tests.scm](./concurrency-tests.scm)

### Dybvig & Hieb, 1988

For posterity, D&H's classic implemetation of Haynes & Friedman's
_engine_ construct using Scheme's first-class continuations.

- [engines.scm](./engines.scm)
- [engines-example.scm](./engines-example.scm)
- [engines-test.scm](./engines-test.scm)

## Continuation Passing Style

- [cps.scm](./cps.scm)
- [cps-examples.scm](./cps-examples.scm)
- [cps-testss.scm](./cps-tests.scm)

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

### Tail-recursive Functions Re-Implemented in CPS

$$
\begin{align*}
\mathop{factorial_{cps}}(n, \ c) & = \mathop{f_{cps}}(n, \ 1, \ c) \\
\text{where} \ \mathop{f_{cps}}(x_0, \ a_0, \ c) & =
\begin{cases}
c(a_0), & \text{if} \ x_0 <= 1 \\
\mathop{-_{cps}}(x_0, \ 1, \lambda x_1 . \mathop{\times_{cps}}(x_0, \ a_0, \ \lambda a_1 . \mathop{f_{cps}}(x_1, \ a_1, \ c))), & \text{otherwise}
\end{cases}
\end{align*}
$$

Assuming $\mathop{-_{cps}}$ and $\mathop{\times_{cps}}$ are the CPS forms of the
subtraction and multiplication operators, respectively.

```scheme
(cps-factorial 3 (lambda (x) x)) ; -> 6
```

Same as previous [tail-recursive
factorial](#tail-recursive-factorial-function) but implemented using
Continuation Passing Style.

$$
\begin{align*}
\mathop{fibonacci_{cps}}(n, \ c) & = \mathop{fib_{cps}}(n, \ 0, \ 1, \ c) \\
\text{where} \ \mathop{fib_{cps}}(x_0, \ a_0, \ a_1, \ c) & =
\begin{cases}
c(a_0), & \text{if} \ x_0 < 1 \\
c(a_1), & \text{if} \ x_0 < 2 \\
\mathop{-_{cps}}(x_0, \ 1, \ \lambda x_1 . \mathop{+_{cps}}(a_0, \ a_1, \lambda a_2 . \mathop{fib_{cps}}(x_1, \ a_1, \ a_2, c))), & \text{otherwise}
\end{cases}
\end{align*}
$$

Assuming $\mathop{-_{cps}}$ and $\mathop{+_{cps}}$ are the CPS forms of the
subtraction and addition operators, respectively.

```scheme
(cps-fibonacci 7 (lambda (x) x)) ; -> 13
```

Same as previous [tail-recursive
fibonacci](#tail-recursive-fibonacci-function) but implemented using
Continuation Passing Style.

[CHICKEN 6]: https://wiki.call-cc.org/
[Racket]: https://racket-lang.org/
