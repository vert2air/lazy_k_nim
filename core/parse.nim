import
  std/strutils,
  std/strformat,
  std/tables,
  patty,
  nimly,
  core

type
  ResultKind* = enum rkOK, rkErr

  Result* = ref object
    case kind*: ResultKind
    of rkOK:
      exp*: LamExpr
      nextIndex*: int
    of rkErr:
      message*: string
      curIndex*: int

  IndexBindTab = TableRef[string, intIx]
  ## 名前をインデックスに変換するためのテーブル型。
  ## nimly を使った、ラムダ式のparserで使用。

variant LamToken:
  TkLambda
  TkDot
  TkNameVar(ch: char)
  TkJot(s: string)
  TkI
  TkIdxVar(idx: intIx)
  TkAppUnlam
  TkAppIota
  TkLP
  TkRP
  TkIgnore
  TkIllegal(token: string, lineNum, colNum: int)

proc parseIntIx(s: string): intIx =
  parseInt(s).toIntIx

niml lamLex[LamToken]:
  "#[^\n]*\n":
    return TkIgnore()
  r"i":
    return TkI()
  r"I":
    return TkNameVar('I')
  r"[Kk]":
    return TkNameVar('K')
  r"[Ss]":
    return TkNameVar('S')
  r"[A-Za-z]":
    return TkNameVar(token.token[0])
  r"_[1-9][0-9]*":
    return TkIdxVar(parseIntIx(token.token[1 .. ^1]))
  r"[01]+":
    return TkJot(token.token)
  r"`":
    return TkAppUnlam()
  r"\*":
    return TkAppIota()
  r"\\":
    return TkLambda()
  r"\.":
    return TkDot()
  r"\(":
    return TkLP()
  r"\)":
    return TkRP()
  "[ \t\n\r]":
    return TkIgnore()
  r".":
    return TkIllegal(token.token, token.lineNum, token.colNum + 1)

proc detect_skip*(r: LamToken): bool =
  if r.kind == LamTokenKind.TkIllegal:
    stderr.writeLine "Detect Illegal char " &
      fmt"({r.lineNum}:{r.colNum}): '{r.token[0]}'=(0x{ord(r.token[0]):02x})"
  r.kind == LamTokenKind.TkIgnore or r.kind == LamTokenKind.TkIllegal

proc bindIdx(expr: LamExpr, table: IndexBindTab, depth: intIx = 0): LamExpr =
  case expr.kind:
  of lkName:
    if expr.name in table:
      result = v(table[expr.name] + depth)
    else:
      result = expr
  of lkAbst:
    result = la expr.lexp.bindIdx(table, depth + 1)
  of lkApp:
    result = expr.fun.bindIdx(table, depth) * expr.oprd.bindIdx(table, depth)
  else:
    result = expr

nimy lamPar[LamToken]:

  exprs[LamExpr]:
    exprs expr_unlam:
      return $1 * $2
    expr_unlam:
      return $1

  expr_unlam[LamExpr]:
    TkI:
      return i
    TkNameVar:
      return nameV($(($1).ch))
    TkIdxVar:
      return v(($1).idx)
    TkAppUnlam expr_unlam expr_unlam:
      return ($2) * ($3)
    TkAppIota expr_iota expr_iota:
      return ($2) * ($3)
    expr_jot:
      return jot($1)
    absts exprs:
      # exprs 内の bindされた lkName は、全て lkVar に変える。
      # absts 内の bind が、外部の式に影響を与えることは無いので、
      # bind後の absts の内容は忘れて良い。
      # var table = newTable[string, int]()
      var table = IndexBindTab()
      for ix in 0 ..< ($1).len:
        # 内側の変数名が優先。先に書かれた値を上書きしながら進む。
        table[$(($1)[ix])] = (($1).len - ix).toIntIx
      var ret = ($2).bindIdx(table)
      for ix in 0 ..< ($1).len:
        ret = la ret
      return ret
    TkLP exprs TkRP:
      return $2

  expr_iota[LamExpr]:
    # expr_unlam との違いは、TkI: のみ。
    TkI:
      return iota
    TkNameVar:
      return nameV($(($1).ch))
    TkIdxVar:
      return v(($1).idx)
    TkAppUnlam expr_unlam expr_unlam:
      return ($2) * ($3)
    TkAppIota expr_iota expr_iota:
      return ($2) * ($3)
    expr_jot:
      return jot($1)
    absts exprs:
      # exprs 内の bindされた lkName は、全て lkVar に変える。
      # absts 内の bind が、外部の式に影響を与えることは無いので、
      # bind後の absts の内容は忘れて良い。
      # var table = newTable[string, int]()
      var table = IndexBindTab()
      for ix in 0 ..< ($1).len:
        # 内側の変数名が優先。先に書かれた値を上書きしながら進む。
        table[$(($1)[ix])] = (($1).len - ix).toIntIx
      var ret = ($2).bindIdx(table)
      for ix in 0 ..< ($1).len:
        ret = la ret
      return ret
    TkLP exprs TkRP:
      return $2

  nameVars[seq[char]]:
    nameVars TkNameVar:
      # 書かれた順に並ぶ。
      return $1 & @[($2).ch]
    TkNameVar:
      return @[($1).ch]

  expr_jot[string]:
    expr_jot TkJot:
      return $1 & ($2).s
    TkJot:
      return ($1).s

  absts[seq[string]]:
    absts abst:
      # 書かれた順に並ぶ。
      return $1 & $2
    abst:
      return $1

  abst[seq[string]]:
    TkLambda nameVars TkDot:
      var ret: seq[string] = @[]
      for v in $2:
        ret.add($v)
      return ret
    TkLambda:
      return @[""]

proc readLazyK*(input: string): Result =
  # コメントを取り除く。
  var trimed: seq[string] = @[]
  for ln in input.splitLines:
    let hash_idx = ln.find('#')
    if hash_idx >= 0:
      # '#' 以降はコメントなので、取り除く。
      trimed.add(ln[0 ..< hash_idx])
    else:
      trimed.add(ln)

  var lamLexer = lamLex.newWithString(trimed.join("\n"))
  lamLexer.ignoreIf = detect_skip
  var parser = lamPar.newParser()
  Result(kind: rkOK, exp: parser.parse(lamLexer), nextIndex: 0)

proc readLazyKFile*(file_name: string): LamExpr =
  var f : File = open(file_name , FileMode.fmRead)
  defer :
    close(f)
  f.readAll().readLazyK.exp
