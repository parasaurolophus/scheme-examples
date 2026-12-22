#!/bin/sh

for f in *-examples.scm; do
    echo "$f":
    csi -s "$f"
    echo
done
