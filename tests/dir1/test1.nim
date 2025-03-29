import ../../core/core
import ../../core/parse

let a: LamExpr = la(la(v(1) * v(2)))
let b: LamExpr = la(v(1))
let v1: LamExpr = v(1)

doAssert toString(a) == "\\ \\ _1_2"
doAssert toString(a * b) == "(\\ \\ _1_2)(\\ _1)"
doAssert toString(b * a) == "(\\ _1)(\\ \\ _1_2)"
doAssert toString(v1 * a) == "_1(\\ \\ _1_2)"
doAssert toString(b * v1) == "(\\ _1)_1"

doAssert toString(s * k)       == "SK"
doAssert toString(s * k * k)   == "SKK"
doAssert toString((s * k) * k) == "SKK"
doAssert toString(s * (k * k)) == "S(KK)"

proc toUnlam(exp: LamExpr): string =
  var nameMng = NameManager(unlam_style: true)
  result = exp.toNamedString(nameMng).val

doAssert toUnlam(s * k)             == "`sk"
doAssert toUnlam(s * k * k)         == "``skk"
doAssert toUnlam((s * k) * k)       == "``skk"
doAssert toUnlam(s * (k * k))       == "`s`kk"
doAssert toUnlam((s * k) * (i * k)) == "``sk`ik"

# doAssert readLazyK("I").exp.toIota == "Unexpected name: I"
doAssert readLazyK("*ii").exp.toString == "*ii"
doAssert readLazyK("*ii").exp.toLambda.beta_red_loop.val.toString == "\\ _1"
doAssert readLazyK("*i*i*ii").exp.toLambda.beta_red_loop.val.toString ==
                                                                    "\\ \\ _2"
doAssert readLazyK("*i*i*i*ii").exp.toLambda.beta_red_loop.val.toString ==
                                                          "\\ \\ \\ _3_1(_2_1)"

doAssert readLazyK("11100").exp.toLambda.beta_red_loop.val.toString ==
                                                                    "\\ \\ _2"
doAssert readLazyK("11111000").exp.toLambda.beta_red_loop.val.toString ==
                                                          "\\ \\ \\ _3_1(_2_1)"
doAssert readLazyK("11111111100000").exp.toLambda.beta_red_loop.val.
                                                            toString == "\\ _1"

doAssert toString(toLambda((s * k) * (i * k))) ==
                          "(\\ \\ \\ _3_1(_2_1))(\\ \\ _2)((\\ _1)(\\ \\ _2))"

doAssert la(la( v(1)*v(2) )).toString == "\\ \\ _1_2"
doAssert (la(la( v(1)*v(2) )) * la(v(3))).beta_red.val.toString ==
                                                                "\\ _1(\\ _4)"

doAssert (k * i).toLambda.beta_red_loop.val.toString == "\\ \\ _1"
doAssert ((s * ((s * (k * s)) * k)) * i).toLambda.beta_red_loop.val.toString ==
                                                              "\\ \\ _2(_2_1)"
doAssert ((s * (k * (((s * s) * (s * (s * i))) * s))) * k).toLambda.
                            beta_red_loop.val.toString == "\\ \\ _2(_2(_2_1))"

doAssert readLazyK("i").exp.toString         == "I"
doAssert readLazyK("`is").exp.toString       == "IS"
doAssert readLazyK("``is`ks").exp.toString   == "IS(KS)"
doAssert readLazyK("``is`k`ss").exp.toString == "IS(K(SS))"

doAssert readLazyK("I").exp.toUnlam           == "i"
doAssert readLazyK("IS").exp.toUnlam          == "`is"
doAssert readLazyK("ISK").exp.toUnlam         == "``isk"
doAssert readLazyK("I(SK)").exp.toUnlam       == "`i`sk"
doAssert readLazyK("I(S(KI))").exp.toUnlam    == "`i`s`ki"
doAssert readLazyK("I(S(KSI)SI)").exp.toUnlam == "`i```s``ksisi"
doAssert readLazyK("I ( S ( K S I ) S I )").exp.toUnlam == "`i```s``ksisi"

## abst_elim のテスト
## この3パターンで全てのruleとeta reductionがカバーできる。
doAssert readLazyK("i").exp.toLambda.abst_elim.toString == "I"
doAssert readLazyK("k").exp.toLambda.abst_elim.toString == "K"
doAssert readLazyK("s").exp.toLambda.abst_elim.toString == "S"
