#!/bin/sh
# ignores SIGTERM and leaves a child behind, for the time limit
trap "" TERM
echo started
(trap "" TERM; while :; do sleep 1; done) &
while :; do sleep 1; done
