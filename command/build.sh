#!/bin/bash

for i in lazy.nim stat.nim beta_reduction.nim abst_elim.nim
do
  # test_church_num.nim の中でベータ簡約を多数行うので、
  # 最適化オプションも追加しておく。
  nim c -d:release --opt:speed --maxLoopIterationsVM:100_000_000 command/$i \
    || break
done

