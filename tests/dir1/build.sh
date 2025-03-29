#!/bin/bash

for i in \
  test1.nim test2.nim test_parser.nim \
  test_commands.nim \
  test_goedel_num.nim test_church_num.nim
do
  # test_church_num.nim の中でベータ簡約を多数行うので、
  # 最適化オプションも追加しておく。
  nim c -d:release --opt:speed --maxLoopIterationsVM:100_000_000 tests/dir1/$i || break
done
