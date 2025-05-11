import
  std/strformat,
  std/strutils,
  std/tables

type
  intIx* = uint16

proc toIntIx*(i: int): intIx =
  if i < 0:
    raise newException(ValueError, "toIntIx: negative value")
  if i > 32767:
    raise newException(ValueError, "toIntIx: too large value")
  i.uint16

type
  LamExprKind* = enum lkVar, lkAbst, lkApp, lkName, lkJot, lkIn

  LamExpr* = ref object
    case kind*: LamExprKind
    of lkVar:  idx*: intIx       ## De Bruijn index を使った変数。0 は使わない。
    of lkAbst: lexp*: LamExpr    ## Lambda抽象。De Bruijn index前提。
    of lkApp:  fun*, oprd*: LamExpr   ## Curry化が前提。引数は oprd 1個のみ。
    of lkName: name*: string     ## "S", "K", "I", "iota", "0", "1"
    of lkJot:  jot*: string
    of lkIn:   in_idx*: int      ## 入力の何文字目か。0～

  Reducing* = ref object
    val*: LamExpr
    done*: bool = true

  StyleInfoKind = enum
    skPureIota  # Iotaのみで構成されている。
    skIotaUnlam # Iotaか、Unlambda のみで構成されている。
    skGeneral   # 上記以外。CCのみの場合もこれ。
    skError     # エラー発生。例) (I)(iota)

  Stringifying = ref object
    val*: string
    styleInfo: StyleInfoKind = skGeneral

  LamExprMemoObj = Table[intIx, LamExpr]
  LamExprMemo = ref LamExprMemoObj

  VarSet = tuple
    name: set[char]
    index: set[intIx]

  DebugSupport* = ref object
    prog_dot*: array[2, int] = [0, 0]
    verbose*: bool = false
    max_car*: int = -1

proc indent(i: int): string =
  for _ in -1 ..< i:
    result &= "  "

proc plam*(e: LamExpr, ind: int = -1): string =
  ## Lambda式を木構造で表示。
  case e.kind
  of lkName: return fmt"{indent(ind)}nameV({e.name})"
  of lkAbst:
    result = indent(ind) & "\\\n"
    result &= plam(e.lexp, ind + 0)
  of lkApp:
    result = indent(ind) & "*\n"
    result &= plam(e.fun, ind + 0) & "\n"
    result &= plam(e.oprd, ind + 0)
  of lkVar: return fmt"{indent(ind)}v({e.idx})"
  of lkJot: return fmt"{indent(ind)}{e.jot}"
  of lkIn:  return fmt"{indent(ind)}input({e.in_idx})"

proc toPool*(val: string): seq[char] =
  for ch in val:
    if ch in " _#": # de Bruijn indexのための予約文字
      result.add(' ')
    else:
      result.add(ch)

type
  pk_policy_kind* = enum
    pk_index
    pk_single_use
    pk_level
    pk_minimum

  NameManager* = ref object
    policy*: pk_policy_kind = pk_index
    name_pool*: seq[char] = toPool(
      "xyz" & "abcdefgh" & "j" & "lmnopqr" & "tuvw" &
      "XYZ" & "ABCDEFGH" & "J" & "LMNOPQR" & "TUVW")
    nameStack: seq[char] = @[]
    unlam_style*: bool = false

var
  next_input_idx:int = 0

  atEndOfInput: bool = false
  ## input_store に保存している内容が最後まで読み込まれたか。
  ## これが true になると、次の入力は 256 が続く。

  input_store: Table[int, int]
  ## 取り込み済みのinput

proc v*(idx: intIx): LamExpr = LamExpr(kind: lkVar, idx: idx)
proc la*(e: LamExpr): LamExpr = LamExpr(kind: lkAbst, lexp: e)
proc nameV*(name: string): LamExpr = LamExpr(kind: lkName, name: name)
proc `*`*(a, b: LamExpr): LamExpr = LamExpr(kind: lkApp, fun: a, oprd: b)
let s* = nameV("S")
let k* = nameV("K")
let i* = nameV("I")
let iota* = nameV("iota")
proc jot*(j: string): LamExpr = LamExpr(kind: lkJot, jot: j)
proc input*(idx: int): LamExpr = LamExpr(kind: lkIn, in_idx: idx)

proc `+`(a, b: VarSet): VarSet =
  (name: a.name + b.name, index: a.index + b.index)

proc `===`*(a, b: LamExpr): bool =
  ## 1つのLamExprが全く同じかを判定する関数。
  ##
  ## パラメータ:
  ## - `a`: 比較する最初のLamExpr。
  ## - `b`: 比較する1番目のLamExpr。
  ##
  ## 戻り値:
  ## - 1つのLamExprが同じ場合はtrue、異なる場合はfalse。
  if a.kind != b.kind:
    return false
  case a.kind
  of lkVar: a.idx == b.idx
  of lkAbst: a.lexp === b.lexp
  of lkApp: a.fun === b.fun and a.oprd === b.oprd
  of lkName: a.name == b.name
  of lkJot: a.jot == b.jot
  of lkIn: a.in_idx == b.in_idx

proc getFreeVars(e: LamExpr, depth: intIx = 0): VarSet =
  case e.kind:
  of lkVar:
    if e.idx > depth: (name: {},       index: {e.idx - depth})
    else:             (name: {},       index: {})
  of lkAbst:          e.lexp.getFreeVars(depth + 1)
  of lkApp:           e.fun.getFreeVars(depth) + e.oprd.getFreeVars(depth)
  of lkName:
    if e.name[0] notin ['I', 'K', 'S', 'i', 'k', 's']:
                      (name: {e.name[0]}, index: {})
    else:
                      (name: {},       index: {})
  of lkJot:           (name: {},       index: {})
  of lkIn:            (name: {},       index: {})

proc enterLambda(nameMng: var NameManager, lexp: LamExpr): char =
  ## 当該ラムダ抽象に対応する 変数名 を返す。
  ## 変数名を割り当てられなければ、空白を返す。
  result = ' '
  case nameMng.policy:
  of pk_index:
    discard
  of pk_minimum:
    # 自由変数の洗い出し
    let fv: VarSet = lexp.getFreeVars
    # 先ず、既に名前が付けられている変数を取得。
    var allname: set[char] = fv.name
    for ix in fv.index:
      # indexdの変数について、割り振った名前を取得。
      allname = allname + { nameMng.nameStack[^ix.int] }
    # poolにある変数名について、割り振られていないものを探す。
    for ch in nameMng.name_pool:
      if ch notin allname:
        # 割り振っていないものを見つけた。
        result = ch
        break
  of pk_level:
    if nameMng.nameStack.len < nameMng.name_pool.len:
      result = nameMng.name_pool[nameMng.nameStack.len]
  of pk_single_use:
    if nameMng.name_pool.len > 0:
      if nameMng.name_pool[0] != '#':
        # 変数名を指定。
        # 逆に変数名の代わりに'#' を指定することで、
        # index変数を指定できるようにする。
        result = nameMng.name_pool[0]
      nameMng.name_pool.delete(0)
  # 末尾に付ける。
  nameMng.nameStack.add(result)

proc leaveLambda(nameMng: var NameManager) =
  let last = nameMng.nameStack.len - 1
  nameMng.nameStack.delete(last)

proc toNamedString*(e: LamExpr, nameMng: var NameManager): Stringifying =
  case e.kind
  of lkVar:
    if e.idx.int <= nameMng.nameStack.len and
        nameMng.nameStack[nameMng.nameStack.len - e.idx.int] != ' ':
      result = Stringifying(val:
          fmt"{nameMng.nameStack[nameMng.nameStack.len - e.idx.int]}")
    else:
      # 変数名の割り当てが無ければ、de Bruijn index で表示。
      result = Stringifying(val: fmt"_{e.idx}")
  of lkAbst:
    # ラムダ抽象が連続している場合、纏めて処理する。
    var new_stack: string = ""
    var abst: LamExpr = e
    while abst.kind == lkAbst:
      # ラムダ抽象だったので、変数を割り当てる。
      new_stack &= nameMng.enterLambda(abst)
      # 本体を更に調べる。
      abst = abst.lexp
    # ラムダ抽象が途切れたところで、再帰呼び出し。
    let ret = abst.toNamedString(nameMng).val
    # ラムダ抽象部分の文字列を作成開始。
    var abst_list = fmt"\{new_stack[0]}"
    # 連続したラムダ抽象が名前付き変数ばかりとは限らない。
    for ix in 1 ..< new_stack.len:
      if new_stack[ix - 1] == ' ':
        abst_list &= fmt"\{new_stack[ix]}"
      elif new_stack[ix - 1] != ' ' and new_stack[ix] == ' ':
        abst_list &= fmt". \ "
      elif new_stack[ix - 1] != ' ' and new_stack[ix] != ' ':
        abst_list &= fmt"{new_stack[ix]}"
    if new_stack[^1] != ' ':
      # 最後が名前付き変数での抽象だった。
      # 本体との区切りのドットが必要。
      abst_list &= "."
    result = Stringifying(val: fmt"{abst_list}{ret}")
    for i in 0 ..< new_stack.len:
      nameMng.leaveLambda
  of lkApp:
    if e.fun === nameV("I") and e.oprd === nameV("iota") or
        e.oprd === nameV("I") and e.fun === nameV("iota"):
      # I と iota の組合せだけは文字列化できない。
      # `ii でも *ii でもないので。
      # エラーでreturnする。
      return Stringifying(val: "(i)(iota)", styleInfo: skError)
    var r_fun = e.fun.toNamedString(nameMng)
    var r_oprd = e.oprd.toNamedString(nameMng)
    var appOp = if nameMng.unlam_style: "`"
                else: ""
    var newStyleInfo = skGeneral
    if r_fun.styleInfo == skPureIota and r_oprd.styleInfo == skPureIota:
      # fun も oprd も完全なIota式だった。
      # "*"で繋げばよいし、繋げた式もまた完全なIota式
      appOp = "*"
      newStyleInfo = skPureIota
    elif e.fun === nameV("iota") or e.oprd === nameV("iota"):
      # nameV("iota") を含む場合、「*」一択。
      # 他方が iota式でないなら、繋げた式も完全な Iota式ではない。
      appOp = "*"
    elif r_fun.styleInfo in [skPureIota, skIotaUnlam] and
        r_oprd.styleInfo in [skPureIota, skIotaUnlam]:
      # 両方 PureIota のケースは除去済みなので、skIotaUnlamが確定。
      newStyleInfo = skIotaUnlam

    if newStyleInfo == skPureIota or
        r_fun.styleInfo in [skIotaUnlam, skPureIota] and
        r_oprd.styleInfo in [skIotaUnlam, skPureIota]:
      # 完全な Iota式か、
      # fun も oprd も完全なCC式かIota式(つまり括弧要らず)で、
      # かつ、Unlambda指定なら、fun や oprd を括弧で括る必要がない。
      result = Stringifying(val: fmt"{appOp}{r_fun.val}{r_oprd.val}",
                            styleInfo: newStyleInfo)
    else:
      if e.fun.kind == lkAbst:
        r_fun.val = fmt"({r_fun.val})"
      case e.oprd.kind:
      of lkAbst:
        r_oprd.val = fmt"({r_oprd.val})"
      of lkApp:
        if r_oprd.styleInfo == skPureIota:
          discard
        elif r_oprd.styleInfo == skIotaUnlam:
          discard
        else:
          r_oprd.val = fmt"({r_oprd.val})"
      else:
        discard
      if r_fun.val[^1].isDigit and r_oprd.val[0].isDigit:
        # fun の末尾が数字で、oprd の先頭が数字だと、区切れが分からない。
        # oprdの先頭が数字なのは、Jotのケースだけなので、" "を挟む。
        r_oprd.val = fmt" {r_oprd.val}"
      result = Stringifying(val: fmt"{app_op}{r_fun.val}{r_oprd.val}",
                            styleInfo: newStyleInfo)
  of lkName:
    case e.name:
    of "iota":
      result = Stringifying(val: "i", styleInfo: skPureIota)
    of "S", "K", "I":
      if nameMng.unlam_style:
        result = Stringifying(val: e.name.toLower, styleInfo: skIotaUnlam)
      else:
        result = Stringifying(val: e.name, styleInfo: skGeneral)
    else:
      result = Stringifying(val: e.name)
  of lkJot:  result = Stringifying(val: e.jot)
  of lkIn:   result = Stringifying(val: fmt" In({e.in_idx})")

proc toString*(e: LamExpr): string =
  ## Lambda式を文字列に変換
  ## De Bruijn index の変数は index のまま表示。
  ## Lazy Kの式でもそれなりに表示する。

  # .toNamedString の nameMng引数は var なので、
  # var宣言と、.toNamedStringの呼び出しを分ける必要がある。
  var nameMng = NameManager()
  e.toNamedString(nameMng).val

proc jot_to_lambda(e: LamExpr): LamExpr =
  let exprS = la(la(la(v(3) * v(1) * (v(2)*v(1)))))
  let exprK = la(la(v(2)))
  result = la(v(1))
  for ch in e.jot:
    case ch:
    of '0': result = result * exprS * exprK
    of '1': result = la(la(result * (v(2) * v(1))))
    else:
      var error: ref ValueError
      error.msg = fmt"Error: Unexpected char {ch} in {e.jot}"
      raise error

proc toLambda*(e: LamExpr): LamExpr =
  ## LazyKの関数をLambda式に置き換える。
  ## ラムダ式が混在していても許容する。
  case e.kind:
  of lkName:
    case e.name:
    of "I": la(v(1))
    of "K": la(la(v(2)))
    of "S": la(la(la(v(3)*v(1)*(v(2)*v(1)))))
    of "iota": la(v(1) * la(la(la(v(3) * v(1) * (v(2)*v(1))))) * la(la(v(2))))
    else: LamExpr(kind: lkName, name: "Unexpected name: " & e.name)
  of lkApp: toLambda(e.fun) * toLambda(e.oprd)
  of lkJot: jot_to_lambda(e)
  of lkAbst: la(toLambda(e.lexp))
  of lkVar: e  # 既にラムダ式なので処理なし。
  of lkIn: e  # 遅延評価されるまで、そのまま。

proc make_number*(n: int): LamExpr =
  ## Church数で n を生成
  var e = v(1)
  for i in 1 .. n:
    e = v(2) * e
  e.la.la

proc make_input(idx: int, debug: DebugSupport): LamExpr =
  ## 入力の idx byte目以降を list にして返却。idx は 0オリジン。
  ## 最後まで読み終えていない場合は、続きをプロミスとして cdr に格納。
  if debug.verbose:
    stderr.writeLine fmt" make_input called: idx: {idx}"
    stderr.writeLine fmt"  idx in input_store: {idx in input_store}"
  if idx in input_store:
    # 読み込み済みのバッファにidx byte目があった。
    if debug.verbose:
      stderr.writeLine fmt"  returns: {input_store[idx]} : ..."
    let ret = la( v(1) *
                  make_number(input_store[idx]) *
                  make_input(idx + 1, debug))
    return ret
  elif atEndOfInput:
    if debug.verbose:
      stderr.writeLine fmt"  returns: 256"
    # 入力が最後に達しているので、input_storeに無ければ、もう増えない。
    # Lazy K では、最後以降は、256 が続くという仕様。
    la( v(1) * make_number(256) * input(idx + 1))
  else:
    if debug.verbose:
      stderr.writeLine fmt"  returns: input({idx})"
    # 未だ何がが来るのかわからないので、次のindexだけを覚えておく。
    input(idx)

proc get_input*(idx: int, debug: DebugSupport): LamExpr =
  ## 入力の idx byte目以降を list にして返却。idx は 0オリジン。
  ## * idx byte目が読み込み済みでない場合、stdin からblockingで読み込む。
  ## * 読み込み済みなら、以降のbyteも読み込み済みの範囲で返却。
  if debug.verbose:
    stderr.writeLine fmt"get_input: Need input index: {idx}"
    stderr.writeLine fmt"  atEndOfInput: {atEndOfInput}"
    stderr.writeLine fmt"  idx in input_store: {idx in input_store}"
  if not atEndOfInput and not (idx in input_store):
    # Input の最後に到達していなくて、入力が足りていない。

    var input_buf: array[1, uint8]
    while next_input_idx <= idx:
      # blocking で、続きを入力待ち。
      var in_cnt = stdin.readBytes(input_buf, 0, input_buf.len)
      if in_cnt > 0:
        # 読み込めた値を input_store に保存。
        input_store[next_input_idx] = input_buf[0].int
        next_input_idx += 1
      if stdin.endOfFile:
        # 入力の最後に達した。ループ終了。
        atEndOfInput = true
        break
  return make_input(idx, debug)

proc app_res(orig: LamExpr, f, o: Reducing): Reducing =
  if f.done:
    if o.done: Reducing(val: f.val * o.val)
    else:      Reducing(val: f.val * orig.oprd)
  else:
    if o.done: Reducing(val: orig.fun * o.val)
    else:      Reducing(val: orig, done: false)

proc deepen*(e: LamExpr, thr, off: intIx): Reducing =
  ## De Bruijn index が thr 以上の変数について、indexを off だけ増加
  ##
  ## Use case: 関数適用を実行
  ## (\ fun) oprd に関数適用する場合、e は、oprd に含まれる式。
  ## e の中の De Bruijn index が thr 以上の変数について、
  ## indexを off だけ増加させる。
  ## e の内部の変数のindexは変えず、外部の変数のindexだけ変える。
  ## また、e にラムダ抽象を含む場合、内外を分けるindexが変わることに注意。
  case e.kind:
  of lkVar:
    # thr 以上のindexの変数が外部の変数。indexを off だけ増加。
    if e.idx >= thr: Reducing(val: v(e.idx + off))
    # それ以外は、oprd に含まれる変数。indexは変えない。
    else:            Reducing(val: e, done: false)
  of lkAbst:
    # e内に導入された変数は置換の対象外。置換対象のindexを1増加する。
    let ans = e.lexp.deepen(thr + 1, off)
    if ans.done:     Reducing(val: la ans.val)
    else:            Reducing(val: e, done: false)
  of lkApp:
    # 関数適用は、関数と引数のそれぞれに適用する。
    let f = e.fun.deepen(thr, off)
    let o = e.oprd.deepen(thr, off)
    app_res(e, f, o)
  of lkName:         Reducing(val: e, done: false)
  of lkJot:          Reducing(val: e, done: false)
  of lkIn:           Reducing(val: e, done: false)

proc shallow(e: LamExpr, thr: intIx): Reducing =
  ## De Bruijn index が thr より大きいの変数について、indexを1減少
  ##
  ## De Bruijn index が thr の変数に関数適用し、
  ## thr の変数が無くなるケースで使用する。
  case e.kind:
  of lkVar:
    if e.idx > thr: Reducing(val: v(e.idx - 1))
    else:           Reducing(val: e, done: false)
  of lkAbst:
    let ans = e.lexp.shallow(thr + 1)
    if ans.done:    Reducing(val: la ans.val)
    else:           Reducing(val: e, done: false)
  of lkApp: 
    let f = e.fun.shallow(thr)
    let o = e.oprd.shallow(thr)
    app_res(e, f, o)
  of lkName:        Reducing(val: e, done: false)
  of lkJot:         Reducing(val: e, done: false)
  of lkIn:          Reducing(val: e, done: false)

proc subst*(e, rep: LamExpr, thr: intIx = 1, off: intIx = 0,
            deepen_memo: LamExprMemo = new LamExprMemoObj): Reducing =
  ## e 中の De Bruijn index = thr の変数を rep で置き換え
  ##
  ## e から index = thr の変数が無くなるので、indexを詰める。
  ## LamExprMemo は、各 off 毎の rep.deepen(1, off) の値のメモ化で使用。
  ##
  ## subst は再帰呼び出しも行うが、起点はbeta簡約のみ。
  ## つまり、(\ e) rep で、e 中の index = 1 の変数を rep に置換する。
  ## e の前の ラムダ抽象は無くなるので、rep のindexは変化しない。
  ## よって、thr と off はそれぞれ 1, 0 で呼び出される。
  ## e中の index 2 以上の変数は index を 1 詰める必要がある。
  ##
  ## 再帰呼び出しでは、(\ \ e1) rep のように、抽象の深さが変わりうる。
  ## この場合、e1 中の index = 2 の変数を rep に置換する。
  ## また、rep 中の index 1 以上の変数は index を 1 増やす必要がある。
  ## 返還後は　\ e1' のようになり、
  ## e1中の index 3 以上の変数は index を 1 詰める必要がある。
  ##
  ## done: true  --> 実際に置き換えた。
  ##       false --> 置き換える変数がなかった。
  case e.kind:
  of lkVar:
    # 丁度 thr のindexの変数のみを置換。
    if e.idx == thr:
      if not (off in deepen_memo):
        deepen_memo[off] = rep.deepen(1, off).val
      Reducing(val: deepen_memo[off])
    elif e.idx > thr: Reducing(val: v(e.idx - 1))
    else:             Reducing(val: e, done: false)
  of lkAbst:
    # e内に導入された変数は置換の対象外。置換対象のindexを1増加する。
    # また外部を指すindexも1増えるので、off も1増加。
    let l = e.lexp.subst(rep, thr + 1, off + 1, deepen_memo)
    if l.done: Reducing(val: la l.val)
    else:      Reducing(val: e, done: false)
  of lkApp:
    # 関数適用は、関数と引数のそれぞれに適用する。
    let f = e.fun.subst(rep, thr, off, deepen_memo)
    let o = e.oprd.subst(rep, thr, off, deepen_memo)
    app_res(e, f, o)
  of lkName:   Reducing(val: e, done: false)
  of lkJot:    Reducing(val: e, done: false)
  # 入力が、外部変数を参照することはないので、置き換え不要。
  of lkIn:     Reducing(val: e, done: false)

proc has_var(e: LamExpr, thr: intIx): bool

proc beta_red*(e_1st: LamExpr,
               debug: DebugSupport = DebugSupport()): Reducing =
  ## 最外最左でbeta簡約を実行。自明な場合複数回繰り返す。
  ##
  ## val: 簡約後の式。出来なかった場合は元の値。
  ## done: true  --> beta簡約に成功。
  ##       false --> beta簡約出来る部分がなかった。
  var e = e_1st
  var done_here = false
  var prog_count = debug.prog_dot[1]
  while true:
    case e.kind:
    of lkApp:
      case e.fun.kind:
      of lkAbst:
        # (\ e) rep で、e 中の index = 1 の変数を rep に置換する。
        let ret = e.fun.lexp.subst(e.oprd)
        case ret.val.kind:
        of lkApp:
          # Root側でbeta簡約出来なかったのなら、
          # lkAppが返ったところで、Root側の状況は変わらない。
          # また、subst結果に beta_red は未適用。
          # 次の最外最左簡約の最優先候補はこの部分式が期待できる。
          e = ret.val
          done_here = true
        else:
          result = Reducing(val: ret.val)
          break
      of lkIn:
        # 入力に置き換えるのは、beta簡約ではない。done_hereはkeep。
        # 入力を置き換えた上で、最初のbeta簡約を試す。
        e = get_input(e.fun.in_idx, debug) * e.oprd
      else:
        let app_fun = beta_red(e.fun, debug)
        if app_fun.done:
          if app_fun.val.kind == lkAbst:
            # fun の簡約で、ラムダ抽象になった。明らかに続けて簡約可能。
            e = app_fun.val * e.oprd
            # 既に簡約しているので、done が true なのは記録する。
            done_here = true
          else:
            # 簡約出来たので、一旦return する。
            result = Reducing(val: app_fun.val * e.oprd)
            break
        else:
          let app_oprd = beta_red(e.oprd, debug)
          if app_oprd.done:
            result = Reducing(val: e.fun * app_oprd.val)
          else:
            result = Reducing(val: e, done: done_here)
          break
    of lkAbst:
      if (e.lexp.kind == lkApp and
          e.lexp.oprd.kind == lkVar and
          e.lexp.oprd.idx == 1 and
          not e.lexp.fun.has_var(1)):
        e = e.lexp.fun.shallow(1).val
        # eta簡約出来たので、done が true なのは記録する。
        done_here = true
      else:
        let app_lexp = beta_red(e.lexp, debug)
        if app_lexp.done:
          result = Reducing(val: app_lexp.val.la)
        else:
          result = Reducing(val: e, done: done_here)
        break
    of lkVar, lkName, lkJot, lkIn:
      # 単なる lkIn の出現はそのままキープ。
      result = Reducing(val: e, done: done_here)
      break
    if debug.prog_dot[1] > 0:
      prog_count -= 1
      if prog_count <= 0:
        stderr.write(".")  # 進行状況を見るために「.」を表示。
        prog_count = debug.prog_dot[1]

proc beta_red_loop*(e: LamExpr,
                    debug: DebugSupport = DebugSupport()): Reducing =
  ## β簡約を変化が無くなるまで繰り返す
  var r = beta_red(e, debug)
  var cnt = 1
  while r.done:
    r = beta_red(r.val, debug)
    cnt += 1
  r

proc has_var(e: LamExpr, thr: intIx): bool =
  ## e が、De Bruijn index が thr の変数を含むか。
  case e.kind:
  of lkVar:  e.idx == thr
  of lkAbst: e.lexp.has_var(thr + 1)
  of lkApp:  e.fun.has_var(thr) or e.oprd.has_var(thr)
  else:      false

proc abst_elim*(e: LamExpr): LamExpr =
  ## λ抽象を除去して、SKIコンビネータ表現に変換
  case e.kind:
  of lkVar: e                                     # Rule 1
  of lkName: e                                    # Rule 1
  of lkApp: abst_elim(e.fun) * abst_elim(e.oprd)  # Rule 2
  of lkAbst:
    if not e.lexp.has_var(1): k * abst_elim(e.lexp.shallow(1).val)  # Rule 3
    elif e.lexp.kind == lkVar and e.lexp.idx == 1: i                # Rule 4
    elif e.lexp.kind == lkAbst: abst_elim(la abst_elim(e.lexp))     # Rule 5
    elif e.lexp.kind == lkApp:
      if e.lexp.oprd.kind == lkVar and e.lexp.oprd.idx == 1 and
          not e.lexp.fun.has_var(1):
        e.lexp.fun.shallow(1).val                      # Eta reduction
      else:
        # Rule 6
        abst_elim(s * abst_elim(la e.lexp.fun) * abst_elim(la e.lexp.oprd))
    else: e
  of lkJot: e  # Jotはλ抽象は含まないので、そのままにする。
  of lkIn: e  # 未確定の入力は、変換しようがないので、そのままにする。
