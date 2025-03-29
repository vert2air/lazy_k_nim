import
  std/algorithm,
  std/parseopt,
  std/strutils,
  std/strformat,
  std/tables,
  ../core/parse,
  ../core/core

type
  Stat* = ref object
    maxDepth*: int    = 0   # Lambda抽象とApp両方の最大の深さ
    maxLamDepth*: int = 0   # Lambda抽象のみの最大の深さ
    maxAppDepth*: int = 0   # Appのみの最大の深さ
    cnt_lambda*: int  = 0
    cnt_var*: int     = 0   # de Bruijn Index
    cnt_I*: int       = 0
    cnt_K*: int       = 0
    cnt_S*: int       = 0
    cnt_Iota*: int    = 0
    cnt_Jot_0*: int   = 0
    cnt_Jot_1*: int   = 0
    freeVar_index*: Table[int, int]
    freeVar_named*: Table[char, int]

proc sortedKeys[T](table: Table[T, int]): seq[T] =
  ## Table のキーをソートして返す。
  ## キーの個数が少ないことが前提。
  ##
  ## ただ .keys だと lent が返るので、sort 出来ない。
  ## 一旦、全部読み出して、ソートして返す。
  for k in table.keys:
    result.add(k)
  result.sort

proc `$`*(st: Stat): string =
  result = fmt"""
Max Depth     : {st.maxDepth:10}
  Abst. Depth : {st.maxLamDepth:10}
  App. Depth  : {st.maxAppDepth:10}
Count:
  Abst.       : {st.cnt_lambda:10}
  Index var.  : {st.cnt_var:10}
  I           : {st.cnt_I:10}
  K           : {st.cnt_K:10}
  S           : {st.cnt_S:10}
  iota        : {st.cnt_Iota:10}
  Jot         : {st.cnt_Jot_0 + st.cnt_Jot_1:10}
    0         : {st.cnt_Jot_0:10}
    1         : {st.cnt_Jot_1:10}
  Free Variables:"""
  for ix in st.freeVar_index.sortedKeys:
    result &= "\n" & fmt"    index _{ix}  : {st.freeVar_index[ix]:10}"
  for na in st.freeVar_named.sortedKeys:
    result &= "\n" & fmt"    named '{na}' : {st.freeVar_named[na]:10}"

proc `==`*(a, b: Stat): bool =
  a.maxDepth == b.maxDepth and
  a.maxLamDepth == b.maxLamDepth and
  a.maxAppDepth == b.maxAppDepth and
  a.cnt_lambda == b.cnt_lambda and
  a.cnt_var == b.cnt_var and
  a.cnt_I == b.cnt_I and
  a.cnt_K == b.cnt_K and
  a.cnt_S == b.cnt_S and
  a.cnt_Iota == b.cnt_Iota and
  a.cnt_Jot_0 == b.cnt_Jot_0 and
  a.cnt_Jot_1 == b.cnt_Jot_1 and
  a.freeVar_index == b.freeVar_index and
  a.freeVar_named == b.freeVar_named

proc `+`*(a, b: Stat): Stat =
  result = Stat(
    maxDepth: max(a.maxDepth, b.maxDepth),
    maxLamDepth: max(a.maxLamDepth, b.maxLamDepth),
    maxAppDepth: max(a.maxAppDepth, b.maxAppDepth),
    cnt_lambda: a.cnt_lambda + b.cnt_lambda,
    cnt_var: a.cnt_var + b.cnt_var,
    cnt_I: a.cnt_I + b.cnt_I,
    cnt_K: a.cnt_K + b.cnt_K,
    cnt_S: a.cnt_S + b.cnt_S,
    cnt_Iota: a.cnt_Iota + b.cnt_Iota,
    cnt_Jot_0: a.cnt_Jot_0 + b.cnt_Jot_0,
    cnt_Jot_1: a.cnt_Jot_1 + b.cnt_Jot_1,
    freeVar_index: Table[int, int](),
    freeVar_named: Table[char, int](),
  )
  for ab in [a, b]:
    for k in ab.freeVar_index.keys:
      if k notin result.freeVar_index:
        result.freeVar_index[k] = 0
      result.freeVar_index[k] += ab.freeVar_index[k]
  for ab in [a, b]:
    for k in ab.freeVar_named.keys:
      if k notin result.freeVar_named:
        result.freeVar_named[k] = 0
      result.freeVar_named[k] += ab.freeVar_named[k]

proc `+=`*(a, b: Stat) =
  a.maxDepth = max(a.maxDepth, b.maxDepth)
  a.maxLamDepth = max(a.maxLamDepth, b.maxLamDepth)
  a.maxAppDepth = max(a.maxAppDepth, b.maxAppDepth)
  a.cnt_lambda = a.cnt_lambda + b.cnt_lambda
  a.cnt_var = a.cnt_var + b.cnt_var
  a.cnt_I = a.cnt_I + b.cnt_I
  a.cnt_K = a.cnt_K + b.cnt_K
  a.cnt_S = a.cnt_S + b.cnt_S
  a.cnt_Iota = a.cnt_Iota + b.cnt_Iota
  a.cnt_Jot_0 = a.cnt_Jot_0 + b.cnt_Jot_0
  a.cnt_Jot_1 = a.cnt_Jot_1 + b.cnt_Jot_1
  for k in b.freeVar_index.keys:
    if k notin a.freeVar_index:
      a.freeVar_index[k] = 0
    a.freeVar_index[k] += b.freeVar_index[k]
  for k in b.freeVar_named.keys:
    if k notin a.freeVar_named:
      a.freeVar_named[k] = 0
    a.freeVar_named[k] += b.freeVar_named[k]

proc incAbst*(a: Stat): Stat =
  result = a + Stat(maxDepth: a.maxDepth + 1,
                    maxLamDepth: a.maxLamDepth + 1,
                    cnt_lambda: 1)

proc incApp*(a: Stat): Stat =
  result = a + Stat(maxDepth: a.maxDepth + 1,
                    maxAppDepth: a.maxAppDepth + 1)

proc stat*(e: LamExpr, lamDepth: intIx = 0): Stat =
  case e.kind:
  of lkVar:  ## De Bruijn index を使った変数。0 は使わない。
    if e.idx <= lamDepth:
      result = Stat(cnt_var: 1)
    else:
      result = Stat()
      result.freeVar_index[(e.idx - lamDepth).int] = 1
  of lkAbst: ## Lambda抽象。De Bruijn index前提。
    result = e.lexp.stat(lamDepth + 1).incAbst
  of lkApp:  ## Curry化が前提。引数は oprd 1個のみ。
    result = (e.fun.stat(lamDepth) + e.oprd.stat(lamDepth)).incApp
  of lkName:
    case e.name:
    of "I":    result = Stat(cnt_I: 1)
    of "K":    result = Stat(cnt_K: 1)
    of "S":    result = Stat(cnt_S: 1)
    of "iota": result = Stat(cnt_Iota: 1)
    else:
      result = Stat()
      result.freeVar_named[e.name[0]] = 1
  of lkJot:
    result = Stat(cnt_Jot_0: e.jot.count('0'),
                  cnt_Jot_1: e.jot.count('1'))
  of lkIn:
    result = Stat()

proc target_expr(): LamExpr =
  for kind, key, val in getopt():
    case kind
    of cmdEnd: break
    of cmdShortOption:
      if key == "e":
        if val.len <= 0:
          stderr.writeLine "Option -e requires an argument."
          quit(1)
        let ret = val.readLazyK
        if ret.kind == rkOK:
          result = ret.exp
      else:
        stderr.writeLine fmt"Unknown option: -{key}"
        quit(1)
    of cmdLongOption:
      stderr.writeLine fmt"Unknown option: --{key}"
      quit(1)
    of cmdArgument:
      result = readLazyKFile(key)

when is_main_module:
  echo $target_expr().stat
