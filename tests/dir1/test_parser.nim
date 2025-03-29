import
  nimly,
  ../../core/parse,
  ../../core/core

#[
nimly の制限で、コンパイル時に以下のoptionを指定する必要がある
--maxLoopIterationsVM:100_000_000 
そのため、testament が使えない。
代わりに生成されたプログラムを手動で実行する。
]#

proc testLex(input: string) =
  echo input
  var lamLexer = lamLex.newWithString(input)
  lamLexer.ignoreIf = detect_skip
  for token in lamLexer.lexIter:
    echo token

proc test_parse(input: string, ground_truth: LamExpr) =
  # echo input.readLazyK.exp.toString
  # echo ground_truth.toString
  doAssert input.readLazyK.exp === ground_truth

proc test_named_str(indexed: string, named: string,
                    policy: pk_policy_kind = pk_minimum, pool: string = "0",
                    unlam_style: bool = false) =
  var nameMng: NameManager = if pool == "0":
      NameManager(policy: policy, unlam_style: unlam_style)
    else:
      var pool_para: seq[char] = @[]
      for ch in pool:
        pool_para.add(ch)
      NameManager(policy: policy, name_pool: pool_para,
                  unlam_style: unlam_style)
  let ret = indexed.readLazyK.exp
  let ret_string = ret.toNamedString(nameMng).val
  # echo fmt"'{indexed}' should be '{named}'"
  # echo fmt"but now, '{ret_string}'"
  doAssert ret_string == named

proc test_to_src(src_dst: string, 
                 policy: pk_policy_kind = pk_minimum, pool: string = "0",
                 unlam_style: bool = false) =
  var nameMng: NameManager = if pool == "0":
      NameManager(policy: policy, unlam_style: unlam_style)
    else:
      var pool_para: seq[char] = @[]
      for ch in pool:
        pool_para.add(ch)
      NameManager(policy: policy, name_pool: pool_para,
                  unlam_style: unlam_style)
  let ret = src_dst.readLazyK.exp.toNamedString(nameMng)
  # echo fmt"'{src_dst}' should return to src. Now, '{ret.val}'"
  doAssert ret.val == src_dst

# 無名変数
test_parse("\\ \\ \\ _3_1(_2_1)", la la la (v(3) * v(1) * (v(2) * v(1))) )
# 名前付き変数
test_parse("\\xyz.xz(yz)",       la la la (v(3) * v(1) * (v(2) * v(1))) )
test_parse("\\fx.f(f(fx))", la la (v(2) * (v(2) * (v(2) * v(1)))))
# 名前付きラムダ式と Lazy Kコードの混在。
test_parse("(\\x.x) S(KS) (\\x.x)", (la v(1)) * s * (k * s) * (la v(1)) )
# 名前付き変数と無名変数の混在
test_parse("\\x . \\ \\ z . xz(_2z)", la la la (v(3) * v(1) * (v(2) * v(1))) )
test_parse("\\ \\y . \\ _3_1(y_1)",    la la la (v(3) * v(1) * (v(2) * v(1))) )
# ラムダ式の本体中のラムダ式、かつ、変数のshadowing
test_parse("\\xyz.xy(\\ay.xayz)z",
  la la la (v(3) * v(2) * (la la (v(5) * v(2) * v(1) * v(3))) * v(1)) )

# こっちが通るとbug。
# test_parse("\\xy.x(SyKI)", la la (v(2) * (s * v(1) * (k * i))) )
# こっちが正しい。
test_parse("\\xy.x(SyKI)", la la (v(2) * (s * v(1) * k * i)) )

# これは、正しく処理できる。括弧が出てきた時点で Lazy K が切れるから。
test_parse("\\xy.x(S(SyK))", la la (v(2) * (s * (s * v(1) * k))) )

# Lazy Kコードに名前付き変数が割り込んだパターン。
test_parse("\\xy.x`s``iyk", la la (v(2) * (s * (i * v(1) * k))) )

# Jot式の前に「_」は不要。逆に_数字は de Bruijn index として扱う。
test_parse("1_: 11100 11100", jot("11110011100") )
test_parse("""
:
1:
12:
""", jot("11") )

test_named_str("\\ _1", "\\x.x")
test_named_str("\\ \\ _2", "\\xy.x")
test_named_str("\\ \\ \\ _3_1(_2_1)", "\\xyz.xz(yz)")

# Shadowing しても影響ない変数は再利用。
test_named_str("\\ \\ _1", "\\xx.x")

# 連続するlambda抽象の途中で名前ありから名前無しに変わる。
test_named_str("\\ \\ \\ \\ _4_3_2_1", "\\xy. \\ \\ xy_2_1", pool="xy")
# 名前なしlambda抽象直後のindex変数では、空白が2個になってしまう。
test_named_str("\\ \\ \\ \\ _2_1_4_3", "\\xy. \\ \\ _2_1xy", pool="xy")
# 自由変数(x)は Shadowing しない。他の候補を使用。
test_named_str("\\ \\ _2x_1", "\\yz.yxz", pool="xyz")
# 空白後の Jot、index変数直後の Jot は半角空白を挟む。
test_named_str("\\ 10_1 10x10", "\\ 10_1 10x10", policy=pk_index)

# 連続するlambda抽象の途中で名前無しから名前ありに変わる。
test_named_str("\\ \\ \\ \\ _4_3_2_1", "\\x. \\ \\ \\y.x_3_2y",
               policy=pk_single_use, pool="x##y")

# Iota記法
test_to_src("`i*ii", unlam_style= true)
test_to_src("I*ii")
test_to_src("*i`ii", unlam_style= true)
test_to_src("*i(II)")
test_to_src("**ii*ii")
# UnlamとIotaの混成は、括弧不要という意味では同じ扱い。
test_to_src("`i`i*ii", unlam_style= true)
test_to_src("`i`*ii`ii", unlam_style= true)
