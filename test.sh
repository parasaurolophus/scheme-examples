#!/bin/sh

for t in *-test.scm; do
    csi -s $t
done
