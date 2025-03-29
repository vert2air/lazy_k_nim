import
    ../../core/lambda_data,
    ../../core/core

doAssert v(1).deepen(1, 0).val.toString == "_1"
doAssert v(1).deepen(1, 1).val.toString == "_2"    # +1
doAssert v(1).deepen(1, 2).val.toString == "_3"    # +2
doAssert v(1).deepen(2, 1).val.toString == "_1"
doAssert v(2).deepen(2, 1).val.toString == "_3"  # +1
doAssert v(3).deepen(2, 1).val.toString == "_4"  # +1
doAssert v(4).deepen(2, 1).val.toString == "_5"  # +1

doAssert la(v(2)).deepen(1, 1).val.toString == "\\ _3"
doAssert la(v(1)).deepen(1, 1).val.toString == "\\ _1"
doAssert la(v(1) * v(2)).deepen(1, 1).val.toString == "\\ _1_3"
doAssert la(v(2) * v(1)).deepen(1, 1).val.toString == "\\ _3_1"
doAssert la(la(v(1) * v(2) * v(3) * v(4))).deepen(1, 1).val.toString ==
                "\\ \\ _1_2_4_5"
doAssert la(la(v(1) * (v(2) * (v(3) * v(4))))).deepen(1, 1).val.toString ==
                "\\ \\ _1(_2(_4_5))"

doAssert v(1).subst(v(5), 1).val.toString == "_5"    # hit
doAssert v(1).subst(v(5), 3).val.toString == "_1"
doAssert v(3).subst(v(5), 3).val.toString == "_5"    # hit
doAssert v(4).subst(v(5), 3).val.toString == "_3"   # 4を詰めて3

doAssert la(v(1)).subst(v(5), 1).val.toString == "\\ _1"
doAssert la(v(2)).subst(v(5), 1).val.toString == "\\ _6"   # hit
doAssert la(v(3)).subst(v(5), 1).val.toString == "\\ _2" # 3を詰めて 2
doAssert la(v(4)).subst(v(5), 1).val.toString == "\\ _3" # 4を詰めて 3

doAssert la(v(1)).subst(v(5), 2).val.toString == "\\ _1"
doAssert la(v(2)).subst(v(5), 2).val.toString == "\\ _2"
doAssert la(v(3)).subst(v(5), 2).val.toString == "\\ _6"   # hit
doAssert la(v(4)).subst(v(5), 2).val.toString == "\\ _3" # 4を詰めて 3

doAssert la(la(v(2))).subst(v(5), 1).val.toString == "\\ \\ _2"
doAssert la(la(v(3))).subst(v(5), 1).val.toString == "\\ \\ _7"   # hit
doAssert la(la(v(4))).subst(v(5), 1).val.toString == "\\ \\ _3" # 4を詰めて 3
doAssert la(la(v(5))).subst(v(5), 1).val.toString == "\\ \\ _4" # 5を詰めて 4

doAssert la(la(v(2))).subst(v(5), 2).val.toString == "\\ \\ _2"
doAssert la(la(v(3))).subst(v(5), 2).val.toString == "\\ \\ _3"
doAssert la(la(v(4))).subst(v(5), 2).val.toString == "\\ \\ _7"   # hit
doAssert la(la(v(5))).subst(v(5), 2).val.toString == "\\ \\ _4" # 5を詰めて 4

doAssert la(v(1) * v(2)).subst(v(5), 2).val.toString == "\\ _1_2"   # not not
doAssert la(v(2) * v(3)).subst(v(5), 2).val.toString == "\\ _2_6"   # not hit
doAssert la(v(3) * v(4)).subst(v(5), 2).val.toString == "\\ _6_3"   # hit over
doAssert la(v(4) * v(5)).subst(v(5), 2).val.toString == "\\ _3_4"   # over over

doAssert la(la(v(1) * v(2))).subst(v(5), 1).val.toString == "\\ \\ _1_2"   # not not
doAssert la(la(v(2) * v(3))).subst(v(5), 1).val.toString == "\\ \\ _2_7"   # not hit
doAssert la(la(v(3) * v(4))).subst(v(5), 1).val.toString == "\\ \\ _7_3"   # hit over
doAssert la(la(v(4) * v(5))).subst(v(5), 1).val.toString == "\\ \\ _3_4"   # over over

let pred = la(la(la( ((v(3) * (la(la(v(1) * (v(2) * v(4)))))) * la(v(2))) * la(v(1)) )))

for n in 1 .. 6:
   doAssert (pred * make_number(n)).beta_red_loop.val.get_number == n - 1
