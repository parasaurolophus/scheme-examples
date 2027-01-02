#!/bin/sh

for t in *-tests.scm; do
    csi -s "$t"
done
