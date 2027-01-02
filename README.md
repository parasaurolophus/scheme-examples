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

**Note:** these examples were all created and tested using [CHICKEN
6]. The examples in the [r5rs](./r5rs/) subdirectory are basically
R⁵RS with a dash of R⁷RS semantics under the covers. They may need a
little tweaking to run in other Scheme dialects. E.g. the easiest way
to run these in [Racket] would be to:

1. Add a `#lang r5rs` line at the top of each file.
2. Replace the various `import` forms with corresponding `#%require`
   forms, e.g.:

        #lang r5rs          ;; <- add this

        ;; (import srfi-64)    <- replace this
        (#%require srfi/64) ;; <- with this

The examples in the [r7rs](./r7rs/) rely on R⁷RS features such as
`define-library` and may need more extensive changes to work correctly
in other Scheme dialects. Some of them are actually just
re-implementations of the same logic as in the [r5rs](./r5rs/)
subdirectory, so you can use them as examples of the kind of
adjustments that may be required across versions of Scheme.

## Data Structures

Efficient, dynamic data structures implemented entirely using `cons`
cells.

- [data-structures.scm](./r5rs/data-structures.scm)
- [data-structures-examples.scm](./r5rs/data-structures-examples.scm)
- [data-structures-tests.scm](./r5rs/data-structures-tests.scm)

or

- [data-structures.scm](./r7rs/data-structures.scm)
- [data-structures-examples.scm](./r7rs/data-structures-examples.scm)
- [data-structures-tests.scm](./r7rs/data-structures-tests.scm)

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

- [tail-recursion.scm](./r5rs/tail-recursion.scm)
- [tail-recursion-examples.scm](./r5rs/tail-recursion-examples.scm)
- [tail-recursion-tests.scm](./r5rs/tail-recursion-tests.scm)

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

## Dynamic Binding

- [dynamic-let.scm](./r5rs/dynamic-let.scm)
- [dynamic-let-examples.scm](./r5rs/dynamic-let-examples.scm)
- [dynamic-let-tests.scm](./r5rs/dynamic-let-tests.scm)

or

- [dynamic-let.scm](./r7rs/dynamic-let.scm)
- [dynamic-let-examples.scm](./r7rs/dynamic-let-examples.scm)
- [dynamic-let-tests.scm](./r7rs/dynamic-let-tests.scm)

The earliest versions of Lisp bound all variables in a single, global
environment. This gave Lisp semantics similar to Church's original
λ-Calculus, but made `lambda` expressions in Lisp highly susceptible
to bugs due to unintended variable capture. The solution was to
introduce lexical closures into Lisp's semantics such that a
procedure, considered as a first-class data-object, encapsulates the
lexical environment in which it was created without the need for the
programmer to take ɑ-conversions into account under most
circumstances. But by the time closures became the norm in Lisp
dialects (including Scheme) a number of idioms had emerged that relied
on the ability for lexically disjoint `lambda` expressions to share a
common set of variable bindings when invoked in overlapping dynamic
execution contexts. To lessen the hew and cry that resulted from such
a massively breaking change to Lisp semantics, most Lisp dialects
(though famously _not_ Scheme, at least in its purest RⁿRS forms)
provide alternative `let`-like forms for dynamically changing the
value of variables without creating new bindings. The macro defined in
[dynamic-let.scm](./r5rs/dynamic-let.scm) provides a R⁵RS-compatible
implmentation of such a `let`-like form.

For example, given:

```scheme
(define foo 'baz)
(define bar 'waka)

(define (p)
  (newline)
  (display foo)
  (newline)
  (display bar)
  (newline))

(p)
```

displays the following output:

```
baz
waka
```

and:

```scheme
(let ((foo 'hoo1)
      (bar 'hoo2))
  (p))
```

also displays:

```
baz
waka
```

because the lexically-scoped bindings of `foo` and `bar` in the `let`
form bear no relationship to the globally scoped bindings visible to
`p`. However, the following:

```scheme
(dynamic-let
 ((foo 'hoo1)
  (bar 'hoo2))
 (p))

(p)
```

displays:

```
hoo1
hoo2

baz
waka
```

because `dynamic-let` sets and restores the values of the global
bindings of `foo` and `bar` rather than introducing a new lexical
scope that happens to contain variables with the same names as the
global ones.

This provides functionality similar to that provided by
`make-parameter` and `parameterize` in R⁷RS except that `dynamic-let`
operates directly on ordinary variables without wrapping the value in
an accessor procedure. Which is "better" is a matter of taste and
use-case: if you need the extra power conferred by passing parameters
to converter functions for dynamic variables, then `make-parameter` /
`parameterize` has you covered while `dynamic-let` does
not. Conversely, if your use-case is the very common (pun-intended re:
`defvar` and "special" variables in Common Lisp) one of simply wanting
to share lexical bindings of plain variables between dynamic scopes,
then `dynamic-let` imposes less overhead at run time than
`make-parameter` / `parameterize`.

Further, note that `dynamic-let` is _not_ the same thing as Common
Lisp's "special" variables, even though both can be used for similar
purposes. For a binding to be global in Common Lisp the variable's
name must be explicitly declared to be special (either at the point of
what would otherwise be a lexical binding using `declare` or globally
using `defvar`). Conversely, there is nothing special about variables
used with `dynamic-let`. I.e. the "magic" of dynamic "binding" is in
the `dynamic-let` form rather than a property of the bindings,
themselves. The difference is that the Common Lisp specification does
not define a global environment while Scheme does. The behavior of
`(setq x 'y)` outside of the lexical scope of any binding form
(`lambda`, `let` etc.) for `x` in Common Lisp is undefined and
different implementations may behave differently. In Scheme, by
contrast, the behavior of `(set! x 'y)` is well-defined, even at the
top level. In particular, the top-level environment behaves like an
outermost lexical scope within which all lexical binding forms are
enclosed. New, ordinary bindings can be introduced into any lexical
scope using `define`. In Common Lisp, by contrast, top-level `defvar`
forms introduce new, special bindings that cut across all lexical
scopes. The practical difference is that `dynamic-let` can be used
with ordinary binding forms to "mix and match" access to particular
variables in both lexically and dynamically scoped styles, while in
Common Lisp a given binding is always either lexically scoped or
"special." In that regard, `make-parameter` / `parameterize` is
similar to Common Lisp except with an even more extreme syntactic and
semantic distinction in types between lexical and dynamic bindings.

## Concurrency from Continuations

Non-trivial, non-sequential flow-of-control constructs using
first-class continuations.

- [concurrency.scm](./r5rs/concurrency.scm)
- [concurrency-examples.scm](./r5rs/concurrency-examples.scm)
- [concurrency-tests.scm](./r5rs/concurrency-tests.scm)

or

- [concurrency.scm](./r7rs/concurrency.scm)
- [concurrency-examples.scm](./r7rs/concurrency-examples.scm)
- [concurrency-tests.scm](./r7rs/concurrency-tests.scm)

This _concurrency_ library provides an extemely simple yet
surprisingly practical co-operative multi-tasking system for dialects
of Scheme lacking direct support for parallel execution. But the real
point is to demonstrate uses of `call-with-current-continuation` that
go beyond the usual "early return" and similarly trivial use cases.

### Dybvig & Hieb, 1988

For posterity, D&H's classic implemetation of Haynes & Friedman's
_engine_ construct using Scheme's first-class continuations.

- [engines.scm](./r5rs/engines.scm)
- [engines-example.scm](./r5rs/engines-example.scm)
- [engines-test.scm](./r5rs/engines-test.scm)

## Continuation Passing Style

- [cps.scm](./r5rs/cps.scm)
- [cps-examples.scm](./r5rs/cps-examples.scm)
- [cps-testss.scm](./r5rs/cps-tests.scm)

_Note that the phrase "Continuation Passing Style" (CPS) refers to a
coding style that is not directly related to Scheme's first-class
continuations nor is it even specific to Scheme (though Scheme has all
the features required of any language to make CPS practical). The
basic principle of continuation passing style is always to pass as a
parameter the location where execution should continue after a called
procedure completes rather than relying on the implicit
return-to-caller behavior of the direct calling style built into most
programming languages (including Scheme). While CPS has become a
staple of programming language theorists and compiler designers, it is
rarely used in real-world application code for good reason, as can be
seen from the following examples. That said, CPS can be viewed as the
ultimate apotheosis of the functional programming style where every
aspect of a program's semantics, including each procedure's "return"
value, is represented as parameters explicitly passed between composed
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

Assuming $-_{cps}$ and $\times_{cps}$ are the CPS forms of the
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

Assuming $-_{cps}$ and $+_{cps}$ are the CPS forms of the subtraction
and addition operators, respectively.

```scheme
(cps-fibonacci 7 (lambda (x) x)) ; -> 13
```

Same as previous [tail-recursive
fibonacci](#tail-recursive-fibonacci-function) but implemented using
Continuation Passing Style.

[CHICKEN 6]: https://wiki.call-cc.org/
[Racket]: https://racket-lang.org/
