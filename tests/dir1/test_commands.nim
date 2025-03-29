import
  std/tables,
  ../../core/parse,
  ../../command/stat

doAssert "xyz".readLazyK.exp.stat == Stat(
  maxDepth: 2, maxAppDepth: 2,
  freeVar_named: {'x': 1, 'y': 1, 'z': 1}.toTable)

doAssert "\\xy.xyz".readLazyK.exp.stat == Stat(
  maxDepth: 4, maxLamDepth: 2, maxAppDepth: 2,
  cnt_lambda: 2,
  cnt_var: 2,
  freeVar_named: {'z': 1}.toTable)

doAssert "\\ \\ _1_2_3_5".readLazyK.exp.stat == Stat(
  maxDepth: 5, maxLamDepth: 2, maxAppDepth: 3,
  cnt_lambda: 2,
  cnt_var: 2,
  freeVar_index: {1: 1, 3: 1}.toTable)
