#!/bin/bash
sw_vers
cp probe.m probe.swift
swiftc -swift-version 5 probe.swift -o probe || exit 1
./probe; echo "rc=$?"
