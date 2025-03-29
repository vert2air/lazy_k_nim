## Gödel number は、LamExpr の構造を数値化したもの。
## この関数は、LamExpr の構造を再帰的に辿り、
## それぞれの要素に対して Gödel number を計算し、
## それらを組み合わせて Gödel number を計算する。
## 
## Gödel number は、LamExpr の構造を一意に表す。
## このため、Gödel number が等しい場合、LamExpr も等しい。

import
  core,
  std/algorithm

type
  goedel_num_type = int

var
  max_var_cnt: goedel_num_type = 10

  gn_rank_sum*: seq[goedel_num_type] = @[0, 3]
  ## 変数の個数毎のgoedel番号の個数
  ##
  ## 含まれる変数の個数が idx 個の lambda式の最初のgoedel数が
  ## gn_rank_sum[idx] になる。
  ##
  ## 変数が0個の場合、goedel数の個数も 0個。
  ## 変数が1個の場合、goedel数は 1 から 3 までの 3個。

  gn_rank_cum*: seq[goedel_num_type] = @[0, 3]
  ## 変数の個数毎のgoedel番号の個数を累積和にしたもの

  gn_struct_bound*: seq[goedel_num_type] = @[0, 3]
  ## 最上位の関数適用の関数と引数に含まれる変数の個数の組み合わせが変わる境界値
  ## 最初の要素は、ゲーデル数が 0　オリジンなので 0。
  ## 2番目の要素は、変数が 1 個の場合の組み合わせ数 3。

  gn_struct*: seq[(int, int)] = @[(1, 0), ]
  ## gn_struct_bound と対応して、変数の個数の組合せ
  ## 0番目は、変数が 1 個で、まだ関数適用がないので、取り合えず (1, 0) としておく。

proc build_gn_analyze_table*() =
  ## goedel number の解析用テーブルを構築
  for var_cnt in 2 .. max_var_cnt:
    var gn_rank_acc: goedel_num_type = 0
    for fun_cnt in 1 .. var_cnt - 1:
      let oprd_cnt = var_cnt - fun_cnt
      let m = gn_rank_sum[fun_cnt] * gn_rank_sum[oprd_cnt]
      gn_struct_bound.add(gn_struct_bound[^1] + m)
      gn_struct.add((fun_cnt, oprd_cnt))
      gn_rank_acc += m
    gn_rank_sum.add(gn_rank_acc)
    gn_rank_cum.add(gn_rank_acc + gn_rank_cum[^1])

proc goedel_num_to_expr*(num: goedel_num_type): LamExpr =
  ## Gödel number を LamExpr に変換
  if num == 0: return i
  if num == 1: return k
  if num == 2: return s
  let str_idx = upperBound(gn_struct_bound, num) - 1
  let (fun_cnt, oprd_cnt) = gn_struct[str_idx]
  # gn_struct_bound 内での順位を求める
  let renum = num - gn_struct_bound[str_idx]
  # fun と oprd に分ける。割り算と剰余
  let fun_ord  = renum div gn_rank_sum[oprd_cnt]
  let oprd_ord = renum - gn_rank_sum[oprd_cnt] * fun_ord
  # カウント内での順位なので、ゲーデル数にするには 0からの下駄を履かせる。
  let fun_gn  = fun_ord  + gn_rank_cum[fun_cnt - 1]
  let oprd_gn = oprd_ord + gn_rank_cum[oprd_cnt - 1]
  return goedel_num_to_expr(fun_gn) * goedel_num_to_expr(oprd_gn)

proc expr_to_goedel_num*(expr: LamExpr): (goedel_num_type, int) =
  ## LamExpr を Gödel number に変換
  ##
  ## expr: LamExpr: goedel数を調べるlambda式
  ##
  ## Return:
  ##  (Goedel数, 含まれる変数の個数)
  case expr.kind:
  of lkName:
    case expr.name:
    of "I": return (0, 1)
    of "K": return (1, 1)
    of "S": return (2, 1)
  of lkApp:
    let (fun_gn,  fun_cnt)  = expr_to_goedel_num(expr.fun)
    let (oprd_gn, oprd_cnt) = expr_to_goedel_num(expr.oprd)
    if fun_cnt < 0 or oprd_cnt < 0:
      return (-1, -1)
    let total_cnt = fun_cnt + oprd_cnt
    let fun_ord_in_same_len  = fun_gn  - gn_rank_cum[fun_cnt  - 1]
    let oprd_ord_in_same_len = oprd_gn - gn_rank_cum[oprd_cnt - 1]
    let grp_idx = (total_cnt - 1) * (total_cnt - 2) div 2 + fun_cnt
    return (fun_ord_in_same_len * gn_rank_sum[oprd_cnt] +
            oprd_ord_in_same_len + gn_struct_bound[grp_idx], total_cnt)
  else:
    return (-1, -1)
