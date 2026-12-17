#!/bin/sh

for f in *-example.scm; do
    echo $f:
    csi -s $f
    echo ''
done
