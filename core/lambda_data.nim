import
  core

##
## Church encoding の 自然数
##

proc get_number*(e: LamExpr): int =
  ## eをChurch数とみなし、その数値を取得
  if e.kind != lkAbst: return -1
  if e.lexp.kind == lkVar and e.lexp.idx == 1: return 1
  if e.lexp.kind != lkAbst: return -1
  var fx = e.lexp.lexp
  var val = 0
  while fx.kind == lkApp:
    if fx.fun.kind != lkVar: return -1
    if fx.fun.idx != 2: return -1
    val += 1
    fx = fx.oprd
  if fx.kind != lkVar: return -1
  if fx.idx != 1: return -1
  val

# Church数の合成は、core/core で使いたかったので、
# そっちに移動させた。
# proc make_number*(n: int): LamExpr

##
## Scott encoding の List
##

proc isCons*(lam: LamExpr): bool =
  ## Scott encoding の cons かどうかを判定
  ## つまり、\ ((1 * car) * cdr) であることを確認する。
  if lam.kind != lkAbst: return false
  if lam.lexp.kind != lkApp: return false
  if lam.lexp.fun.kind != lkApp: return false
  if lam.lexp.fun.fun.kind != lkVar: return false
  return lam.lexp.fun.fun.idx == 1
  # 正しく Scott encode された list なら、
  # car に index 1 の変数が含まれることはないので、
  # わざわざ確認することはしない。

proc decons*(lam: LamExpr): (LamExpr, LamExpr) =
  ## Scott encoding の cons を、car と cdr に分解
  ## lam.isCons == true を確認した上で使用すること。
  (lam.lexp.fun.oprd, lam.lexp.oprd)
