import ../../core/core
import ../../core/parse
import ../../core/lambda_data

proc lk2num(s: string): int =
  readLazyK(s).exp.toLambda.beta_red_loop.val.get_number

doAssert   0 == "`ki".lk2num
doAssert   1 == "i".lk2num
doAssert   2 == "` `s``s`ksk i".lk2num
doAssert   3 == "``s`k```ss`s`sisk".lk2num
doAssert   4 == "` ``sii ` `s``s`ksk i".lk2num
doAssert   5 == "` `s``s`ksk ` ``sii ` `s``s`ksk i".lk2num
doAssert   6 == "` `s``s`ksk ` `s``s`ksk ` ``sii ` `s``s`ksk i".lk2num
doAssert   7 == "` `s``s`ksk ` `s``s`ksk ` `s``s`ksk ` ``sii ` `s``s`ksk i".lk2num
doAssert   8 == "` ``s`k```ss`s`sisk ` `s``s`ksk i".lk2num
doAssert   9 == "` ` `s``s`ksk i ``s`k```ss`s`sisk".lk2num
doAssert  10 == "` `s``s`ksk ` ` `s``s`ksk i ``s`k```ss`s`sisk".lk2num
doAssert  11 == "` `s``s`ksk ` `s``s`ksk ` ` `s``s`ksk i ``s`k```ss`s`sisk".lk2num
doAssert  12 == "`` ``s`ksk ``s`k```ss`s`sisk ` ``sii ` `s``s`ksk i".lk2num
doAssert  13 == "` `s``s`ksk `` ``s`ksk ``s`k```ss`s`sisk ` ``sii ` `s``s`ksk i".lk2num
doAssert  14 == "` `s``s`ksk ` `s``s`ksk `` ``s`ksk ``s`k```ss`s`sisk ` ``sii ` `s``s`ksk i".lk2num
doAssert  15 == "`` ``s`ksk ``s`k```ss`s`sisk ` `s``s`ksk ` ``sii ` `s``s`ksk i".lk2num
doAssert  16 == "```s`sii``s``s`kski".lk2num
doAssert  17 == "` `s``s`ksk ```s`sii``s``s`kski".lk2num
doAssert  18 == "` `s``s`ksk ` `s``s`ksk ```s`sii``s``s`kski".lk2num
doAssert  19 == "` `s``s`ksk ` `s``s`ksk ` `s``s`ksk ```s`sii``s``s`kski".lk2num
doAssert  20 == "`` ``s`ksk ` ``sii ` `s``s`ksk i ` `s``s`ksk ` ``sii ` `s``s`ksk i".lk2num
doAssert  21 == "` `s``s`ksk `` ``s`ksk ` ``sii ` `s``s`ksk i ` `s``s`ksk ` ``sii ` `s``s`ksk i".lk2num
doAssert  22 == "`` ``s`ksk ` `s``s`ksk i ` `s``s`ksk ` `s``s`ksk ` ` `s``s`ksk i ``s`k```ss`s`sisk".lk2num
doAssert  23 == "` `s``s`ksk `` ``s`ksk ` `s``s`ksk i ` `s``s`ksk ` `s``s`ksk ` ` `s``s`ksk i ``s`k```ss`s`sisk".lk2num
doAssert  24 == "`` ``s`ksk ``s`k```ss`s`sisk ` ``s`k```ss`s`sisk ` `s``s`ksk i".lk2num
doAssert  25 == "` ` `s``s`ksk i ` `s``s`ksk ` ``sii ` `s``s`ksk i".lk2num
doAssert  26 == "` `s``s`ksk ` ` `s``s`ksk i ` `s``s`ksk ` ``sii ` `s``s`ksk i".lk2num
doAssert  27 == "` ``sii ``s`k```ss`s`sisk".lk2num
doAssert  28 == "` `s``s`ksk ` ``sii ``s`k```ss`s`sisk".lk2num
doAssert  29 == "` `s``s`ksk ` `s``s`ksk ` ``sii ``s`k```ss`s`sisk".lk2num
doAssert  30 == "` `s``s`ksk ` `s``s`ksk ` `s``s`ksk ` ``sii ``s`k```ss`s`sisk".lk2num
doAssert  31 == "`` ``si`k`s``s`ksk ` ``sii ` `s``s`ksk i ` ``sii ``s`k```ss`s`sisk".lk2num
doAssert  32 == "` ` `s``s`ksk ` ``sii ` `s``s`ksk i ` `s``s`ksk i".lk2num
doAssert  33 == "` `s``s`ksk ` ` `s``s`ksk ` ``sii ` `s``s`ksk i ` `s``s`ksk i".lk2num
doAssert  34 == "`` ``s`ksk ` `s``s`ksk i ` `s``s`ksk ```s`sii``s``s`kski".lk2num
doAssert  35 == "` `s``s`ksk `` ``s`ksk ` `s``s`ksk i ` `s``s`ksk ```s`sii``s``s`kski".lk2num
doAssert  36 == "` ` `s``s`ksk i ` `s``s`ksk ` `s``s`ksk ` ``sii ` `s``s`ksk i".lk2num
doAssert  37 == "` `s``s`ksk ` ` `s``s`ksk i ` `s``s`ksk ` `s``s`ksk ` ``sii ` `s``s`ksk i".lk2num
doAssert  38 == "` `s``s`ksk ` `s``s`ksk ` ` `s``s`ksk i ` `s``s`ksk ` `s``s`ksk ` ``sii ` `s``s`ksk i".lk2num
doAssert  39 == "` `s``s`ksk ` `s``s`ksk ` `s``s`ksk ` ` `s``s`ksk i ` `s``s`ksk ` `s``s`ksk ` ``sii ` `s``s`ksk i".lk2num
doAssert  40 == "`` ``s`ksk ` ``sii ` `s``s`ksk i ` `s``s`ksk ` ` `s``s`ksk i ``s`k```ss`s`sisk".lk2num
doAssert  41 == "` `s``s`ksk `` ``s`ksk ` ``sii ` `s``s`ksk i ` `s``s`ksk ` ` `s``s`ksk i ``s`k```ss`s`sisk".lk2num
doAssert  42 == "`` ``s`ksk ` `s``s`ksk i ` `s``s`ksk `` ``s`ksk ` ``sii ` `s``s`ksk i ` `s``s`ksk ` ``sii ` `s``s`ksk i".lk2num
doAssert  43 == "`` ``si`k`s``s`ksk ```s`sii``s``s`kski ` ``sii ``s`k```ss`s`sisk".lk2num
doAssert  44 == "` `s``s`ksk `` ``si`k`s``s`ksk ```s`sii``s``s`kski ` ``sii ``s`k```ss`s`sisk".lk2num
doAssert  45 == "`` ``s`ksk ` `s``s`ksk ` ``sii ` `s``s`ksk i ` ` `s``s`ksk i ``s`k```ss`s`sisk".lk2num
doAssert  46 == "` `s``s`ksk `` ``s`ksk ` `s``s`ksk ` ``sii ` `s``s`ksk i ` ` `s``s`ksk i ``s`k```ss`s`sisk".lk2num
doAssert  47 == "` `s``s`ksk ` `s``s`ksk `` ``s`ksk ` `s``s`ksk ` ``sii ` `s``s`ksk i ` ` `s``s`ksk i ``s`k```ss`s`sisk".lk2num
doAssert  48 == "`` ``s`ksk ``s`k```ss`s`sisk ```s`sii``s``s`kski".lk2num
doAssert  49 == "` `s``s`ksk `` ``s`ksk ``s`k```ss`s`sisk ```s`sii``s``s`kski".lk2num
doAssert  50 == "`` ``s`ksk ` `s``s`ksk i ` ` `s``s`ksk i ` `s``s`ksk ` ``sii ` `s``s`ksk i".lk2num
doAssert  51 == "`` ``s`ksk ``s`k```ss`s`sisk ` `s``s`ksk ```s`sii``s``s`kski".lk2num
doAssert  52 == "` `s``s`ksk `` ``s`ksk ``s`k```ss`s`sisk ` `s``s`ksk ```s`sii``s``s`kski".lk2num
doAssert  53 == "` `s``s`ksk ` `s``s`ksk `` ``s`ksk ``s`k```ss`s`sisk ` `s``s`ksk ```s`sii``s``s`kski".lk2num
doAssert  54 == "`` ``s`ksk ` `s``s`ksk i ` ``sii ``s`k```ss`s`sisk".lk2num
doAssert  55 == "` `s``s`ksk `` ``s`ksk ` `s``s`ksk i ` ``sii ``s`k```ss`s`sisk".lk2num
doAssert  56 == "`` ``s`ksk ` `s``s`ksk i ` `s``s`ksk ` ``sii ``s`k```ss`s`sisk".lk2num
doAssert  57 == "` `s``s`ksk `` ``s`ksk ` `s``s`ksk i ` `s``s`ksk ` ``sii ``s`k```ss`s`sisk".lk2num
doAssert  58 == "`` ``s`ksk ` `s``s`ksk i ` `s``s`ksk ` `s``s`ksk ` ``sii ``s`k```ss`s`sisk".lk2num
doAssert  59 == "` `s``s`ksk `` ``s`ksk ` `s``s`ksk i ` `s``s`ksk ` `s``s`ksk ` ``sii ``s`k```ss`s`sisk".lk2num
doAssert  60 == "`` ``s`ksk ` `s``s`ksk i ` `s``s`ksk ` `s``s`ksk ` `s``s`ksk ` ``sii ``s`k```ss`s`sisk".lk2num
doAssert  61 == "` `s``s`ksk `` ``s`ksk ` `s``s`ksk i ` `s``s`ksk ` `s``s`ksk ` `s``s`ksk ` ``sii ``s`k```ss`s`sisk".lk2num
doAssert  62 == "`` ``s`ksk ` `s``s`ksk i `` ``si`k`s``s`ksk ` ``sii ` `s``s`ksk i ` ``sii ``s`k```ss`s`sisk".lk2num
doAssert  63 == "`` ``s`ksk ` `s``s`ksk ` `s``s`ksk ` `s``s`ksk ` ``sii ` `s``s`ksk i ` ` `s``s`ksk i ``s`k```ss`s`sisk".lk2num
doAssert  64 == "` ``s`k```ss`s`sisk ` ``sii ` `s``s`ksk i".lk2num
doAssert  65 == "` `s``s`ksk ` ``s`k```ss`s`sisk ` ``sii ` `s``s`ksk i".lk2num
doAssert  66 == "` `s``s`ksk ` `s``s`ksk ` ``s`k```ss`s`sisk ` ``sii ` `s``s`ksk i".lk2num
doAssert  67 == "` `s``s`ksk ` `s``s`ksk ` `s``s`ksk ` ``s`k```ss`s`sisk ` ``sii ` `s``s`ksk i".lk2num
doAssert  68 == "`` ``s`ksk ` ``sii ` `s``s`ksk i ` `s``s`ksk ```s`sii``s``s`kski".lk2num
doAssert  69 == "` `s``s`ksk `` ``s`ksk ` ``sii ` `s``s`ksk i ` `s``s`ksk ```s`sii``s``s`kski".lk2num
doAssert  70 == "` `s``s`ksk ` `s``s`ksk `` ``s`ksk ` ``sii ` `s``s`ksk i ` `s``s`ksk ```s`sii``s``s`kski".lk2num
doAssert  71 == "` `s``s`ksk ` `s``s`ksk ` `s``s`ksk `` ``s`ksk ` ``sii ` `s``s`ksk i ` `s``s`ksk ```s`sii``s``s`kski".lk2num
doAssert  72 == "`` ``s`ksk ` ``sii ` `s``s`ksk i ` `s``s`ksk ` `s``s`ksk ```s`sii``s``s`kski".lk2num
doAssert  73 == "` `s``s`ksk `` ``s`ksk ` ``sii ` `s``s`ksk i ` `s``s`ksk ` `s``s`ksk ```s`sii``s``s`kski".lk2num
doAssert  74 == "`` ``s`ksk ` `s``s`ksk i ` `s``s`ksk ` ` `s``s`ksk i ` `s``s`ksk ` `s``s`ksk ` ``sii ` `s``s`ksk i".lk2num
doAssert  75 == "`` ``s`ksk ``s`k```ss`s`sisk ` ` `s``s`ksk i ` `s``s`ksk ` ``sii ` `s``s`ksk i".lk2num
doAssert  76 == "` `s``s`ksk `` ``s`ksk ``s`k```ss`s`sisk ` ` `s``s`ksk i ` `s``s`ksk ` ``sii ` `s``s`ksk i".lk2num
doAssert  77 == "` `s``s`ksk ` `s``s`ksk `` ``s`ksk ``s`k```ss`s`sisk ` ` `s``s`ksk i ` `s``s`ksk ` ``sii ` `s``s`ksk i".lk2num
doAssert  78 == "`` ``s`ksk ``s`k```ss`s`sisk ` `s``s`ksk ` ` `s``s`ksk i ` `s``s`ksk ` ``sii ` `s``s`ksk i".lk2num
doAssert  79 == "` `s``s`ksk `` ``s`ksk ``s`k```ss`s`sisk ` `s``s`ksk ` ` `s``s`ksk i ` `s``s`ksk ` ``sii ` `s``s`ksk i".lk2num
doAssert  80 == "`` ``s`ksk ` `s``s`ksk ` ``sii ` `s``s`ksk i ```s`sii``s``s`kski".lk2num
doAssert  81 == "` ` ``sii ` `s``s`ksk i ``s`k```ss`s`sisk".lk2num
doAssert  82 == "` `s``s`ksk ` ` ``sii ` `s``s`ksk i ``s`k```ss`s`sisk".lk2num
doAssert  83 == "` `s``s`ksk ` `s``s`ksk ` ` ``sii ` `s``s`ksk i ``s`k```ss`s`sisk".lk2num
doAssert  84 == "`` ``s`ksk ``s`k```ss`s`sisk ` `s``s`ksk ` ``sii ``s`k```ss`s`sisk".lk2num
doAssert  85 == "`` ``s`ksk ` `s``s`ksk ` ``sii ` `s``s`ksk i ` `s``s`ksk ```s`sii``s``s`kski".lk2num
doAssert  86 == "` `s``s`ksk `` ``s`ksk ` `s``s`ksk ` ``sii ` `s``s`ksk i ` `s``s`ksk ```s`sii``s``s`kski".lk2num
doAssert  87 == "`` ``s`ksk ``s`k```ss`s`sisk ` `s``s`ksk ` `s``s`ksk ` ``sii ``s`k```ss`s`sisk".lk2num
doAssert  88 == "` `s``s`ksk `` ``s`ksk ``s`k```ss`s`sisk ` `s``s`ksk ` `s``s`ksk ` ``sii ``s`k```ss`s`sisk".lk2num
doAssert  89 == "`` ``si`k`s``s`ksk ` ``s`k```ss`s`sisk ` `s``s`ksk i ` ` ``sii ` `s``s`ksk i ``s`k```ss`s`sisk".lk2num
doAssert  90 == "`` ``s`ksk ` `s``s`ksk ` ``sii ` `s``s`ksk i ` `s``s`ksk ` `s``s`ksk ```s`sii``s``s`kski".lk2num
doAssert  91 == "`` ``si`k`s``s`ksk ` ``sii ``s`k```ss`s`sisk ` ``s`k```ss`s`sisk ` ``sii ` `s``s`ksk i".lk2num
doAssert  92 == "` `s``s`ksk `` ``si`k`s``s`ksk ` ``sii ``s`k```ss`s`sisk ` ``s`k```ss`s`sisk ` ``sii ` `s``s`ksk i".lk2num
doAssert  93 == "`` ``s`ksk ``s`k```ss`s`sisk `` ``si`k`s``s`ksk ` ``sii ` `s``s`ksk i ` ``sii ``s`k```ss`s`sisk".lk2num
doAssert  94 == "` `s``s`ksk `` ``s`ksk ``s`k```ss`s`sisk `` ``si`k`s``s`ksk ` ``sii ` `s``s`ksk i ` ``sii ``s`k```ss`s`sisk".lk2num
doAssert  95 == "`` ``s`ksk ` `s``s`ksk ` ``sii ` `s``s`ksk i ` `s``s`ksk ` `s``s`ksk ` `s``s`ksk ```s`sii``s``s`kski".lk2num
doAssert  96 == "`` ``s`ksk ` `s``s`ksk i `` ``s`ksk ``s`k```ss`s`sisk ```s`sii``s``s`kski".lk2num
doAssert  97 == "`` ``si`k`s``s`ksk ```s`sii``s``s`kski ` ` ``sii ` `s``s`ksk i ``s`k```ss`s`sisk".lk2num
doAssert  98 == "`` ``s`ksk ` `s``s`ksk i ` `s``s`ksk `` ``s`ksk ``s`k```ss`s`sisk ```s`sii``s``s`kski".lk2num
doAssert  99 == "`` ``s`ksk ``s`k```ss`s`sisk ` `s``s`ksk ` ` `s``s`ksk ` ``sii ` `s``s`ksk i ` `s``s`ksk i".lk2num
doAssert 100 == "` ` `s``s`ksk i ` `s``s`ksk ` ` `s``s`ksk i ``s`k```ss`s`sisk".lk2num
doAssert 101 == "` `s``s`ksk ` ` `s``s`ksk i ` `s``s`ksk ` ` `s``s`ksk i ``s`k```ss`s`sisk".lk2num
doAssert 102 == "` `s``s`ksk ` `s``s`ksk ` ` `s``s`ksk i ` `s``s`ksk ` ` `s``s`ksk i ``s`k```ss`s`sisk".lk2num
doAssert 103 == "` `s``s`ksk ` `s``s`ksk ` `s``s`ksk ` ` `s``s`ksk i ` `s``s`ksk ` ` `s``s`ksk i ``s`k```ss`s`sisk".lk2num
doAssert 104 == "`` ``s`ksk ` ``sii ` `s``s`ksk i ` `s``s`ksk ` ` `s``s`ksk i ` `s``s`ksk ` ``sii ` `s``s`ksk i".lk2num
doAssert 105 == "` `s``s`ksk `` ``s`ksk ` ``sii ` `s``s`ksk i ` `s``s`ksk ` ` `s``s`ksk i ` `s``s`ksk ` ``sii ` `s``s`ksk i".lk2num
doAssert 106 == "`` ``si`k`s``s`ksk ` ` `s``s`ksk i ` `s``s`ksk ` ``sii ` `s``s`ksk i ` ` ``sii ` `s``s`ksk i ``s`k```ss`s`sisk".lk2num
doAssert 107 == "`` ``si`k`s``s`ksk ` ``sii ``s`k```ss`s`sisk `` ``s`ksk ` `s``s`ksk ` ``sii ` `s``s`ksk i ```s`sii``s``s`kski".lk2num
doAssert 108 == "`` ``s`ksk ` ``sii ` `s``s`ksk i ` ``sii ``s`k```ss`s`sisk".lk2num
doAssert 109 == "` `s``s`ksk `` ``s`ksk ` ``sii ` `s``s`ksk i ` ``sii ``s`k```ss`s`sisk".lk2num
doAssert 110 == "` `s``s`ksk ` `s``s`ksk `` ``s`ksk ` ``sii ` `s``s`ksk i ` ``sii ``s`k```ss`s`sisk".lk2num
doAssert 111 == "` `s``s`ksk ` `s``s`ksk ` `s``s`ksk `` ``s`ksk ` ``sii ` `s``s`ksk i ` ``sii ``s`k```ss`s`sisk".lk2num
doAssert 112 == "`` ``s`ksk ` ``sii ` `s``s`ksk i ` `s``s`ksk ` ``sii ``s`k```ss`s`sisk".lk2num
doAssert 113 == "` `s``s`ksk `` ``s`ksk ` ``sii ` `s``s`ksk i ` `s``s`ksk ` ``sii ``s`k```ss`s`sisk".lk2num
doAssert 114 == "` `s``s`ksk ` `s``s`ksk `` ``s`ksk ` ``sii ` `s``s`ksk i ` `s``s`ksk ` ``sii ``s`k```ss`s`sisk".lk2num
doAssert 115 == "` `s``s`ksk ` `s``s`ksk ` `s``s`ksk `` ``s`ksk ` ``sii ` `s``s`ksk i ` `s``s`ksk ` ``sii ``s`k```ss`s`sisk".lk2num
doAssert 116 == "`` ``s`ksk ` ``sii ` `s``s`ksk i ` `s``s`ksk ` `s``s`ksk ` ``sii ``s`k```ss`s`sisk".lk2num
doAssert 117 == "` `s``s`ksk `` ``s`ksk ` ``sii ` `s``s`ksk i ` `s``s`ksk ` `s``s`ksk ` ``sii ``s`k```ss`s`sisk".lk2num
doAssert 118 == "` `s``s`ksk ` `s``s`ksk `` ``s`ksk ` ``sii ` `s``s`ksk i ` `s``s`ksk ` `s``s`ksk ` ``sii ``s`k```ss`s`sisk".lk2num
doAssert 119 == "`` ``s`ksk ` `s``s`ksk ` `s``s`ksk ` `s``s`ksk ` ``sii ` `s``s`ksk i ` `s``s`ksk ```s`sii``s``s`kski".lk2num
doAssert 120 == "`` ``s`ksk ` ``sii ` `s``s`ksk i ` `s``s`ksk ` `s``s`ksk ` `s``s`ksk ` ``sii ``s`k```ss`s`sisk".lk2num
doAssert 121 == "` ` `s``s`ksk i ` `s``s`ksk ` `s``s`ksk ` ` `s``s`ksk i ``s`k```ss`s`sisk".lk2num
doAssert 122 == "` `s``s`ksk ` ` `s``s`ksk i ` `s``s`ksk ` `s``s`ksk ` ` `s``s`ksk i ``s`k```ss`s`sisk".lk2num
doAssert 123 == "` `s``s`ksk ` `s``s`ksk ` ` `s``s`ksk i ` `s``s`ksk ` `s``s`ksk ` ` `s``s`ksk i ``s`k```ss`s`sisk".lk2num
doAssert 124 == "`` ``s`ksk ` ``sii ` `s``s`ksk i `` ``si`k`s``s`ksk ` ``sii ` `s``s`ksk i ` ``sii ``s`k```ss`s`sisk".lk2num
doAssert 125 == "` ``s`k```ss`s`sisk ` `s``s`ksk ` ``sii ` `s``s`ksk i".lk2num
doAssert 126 == "` `s``s`ksk ` ``s`k```ss`s`sisk ` `s``s`ksk ` ``sii ` `s``s`ksk i".lk2num
doAssert 127 == "` `s``s`ksk ` `s``s`ksk ` ``s`k```ss`s`sisk ` `s``s`ksk ` ``sii ` `s``s`ksk i".lk2num
doAssert 128 == "`` ``s`ksk ` `s``s`ksk i ` ``s`k```ss`s`sisk ` ``sii ` `s``s`ksk i".lk2num
doAssert 129 == "` `s``s`ksk `` ``s`ksk ` `s``s`ksk i ` ``s`k```ss`s`sisk ` ``sii ` `s``s`ksk i".lk2num
doAssert 130 == "`` ``s`ksk ` `s``s`ksk i ` `s``s`ksk ` ``s`k```ss`s`sisk ` ``sii ` `s``s`ksk i".lk2num
doAssert 131 == "` `s``s`ksk `` ``s`ksk ` `s``s`ksk i ` `s``s`ksk ` ``s`k```ss`s`sisk ` ``sii ` `s``s`ksk i".lk2num
doAssert 132 == "`` ``s`ksk ` `s``s`ksk i ` `s``s`ksk ` `s``s`ksk ` ``s`k```ss`s`sisk ` ``sii ` `s``s`ksk i".lk2num
doAssert 133 == "` `s``s`ksk `` ``s`ksk ` `s``s`ksk i ` `s``s`ksk ` `s``s`ksk ` ``s`k```ss`s`sisk ` ``sii ` `s``s`ksk i".lk2num
doAssert 134 == "`` ``s`ksk ` `s``s`ksk i ` `s``s`ksk ` `s``s`ksk ` `s``s`ksk ` ``s`k```ss`s`sisk ` ``sii ` `s``s`ksk i".lk2num
doAssert 135 == "`` ``s`ksk ` `s``s`ksk ` ``sii ` `s``s`ksk i ` ``sii ``s`k```ss`s`sisk".lk2num
doAssert 136 == "`` ``s`ksk ` ``s`k```ss`s`sisk ` `s``s`ksk i ` `s``s`ksk ```s`sii``s``s`kski".lk2num
doAssert 137 == "` `s``s`ksk `` ``s`ksk ` ``s`k```ss`s`sisk ` `s``s`ksk i ` `s``s`ksk ```s`sii``s``s`kski".lk2num
doAssert 138 == "`` ``s`ksk ` `s``s`ksk i ` `s``s`ksk `` ``s`ksk ` ``sii ` `s``s`ksk i ` `s``s`ksk ```s`sii``s``s`kski".lk2num
doAssert 139 == "`` ``si`k`s``s`ksk ` ``sii ` `s``s`ksk i `` ``s`ksk ` `s``s`ksk ` ``sii ` `s``s`ksk i ` ``sii ``s`k```ss`s`sisk".lk2num
doAssert 140 == "`` ``s`ksk ` `s``s`ksk ` ``sii ` `s``s`ksk i ` `s``s`ksk ` ``sii ``s`k```ss`s`sisk".lk2num
doAssert 141 == "` `s``s`ksk `` ``s`ksk ` `s``s`ksk ` ``sii ` `s``s`ksk i ` `s``s`ksk ` ``sii ``s`k```ss`s`sisk".lk2num
doAssert 142 == "` `s``s`ksk ` `s``s`ksk `` ``s`ksk ` `s``s`ksk ` ``sii ` `s``s`ksk i ` `s``s`ksk ` ``sii ``s`k```ss`s`sisk".lk2num
doAssert 143 == "` `s``s`ksk ` `s``s`ksk ` `s``s`ksk `` ``s`ksk ` `s``s`ksk ` ``sii ` `s``s`ksk i ` `s``s`ksk ` ``sii ``s`k```ss`s`sisk".lk2num
doAssert 144 == "` ` `s``s`ksk i `` ``s`ksk ``s`k```ss`s`sisk ` ``sii ` `s``s`ksk i".lk2num
doAssert 145 == "` `s``s`ksk ` ` `s``s`ksk i `` ``s`ksk ``s`k```ss`s`sisk ` ``sii ` `s``s`ksk i".lk2num
doAssert 146 == "` `s``s`ksk ` `s``s`ksk ` ` `s``s`ksk i `` ``s`ksk ``s`k```ss`s`sisk ` ``sii ` `s``s`ksk i".lk2num
doAssert 147 == "`` ``s`ksk ``s`k```ss`s`sisk ` `s``s`ksk `` ``s`ksk ``s`k```ss`s`sisk ```s`sii``s``s`kski".lk2num
doAssert 148 == "`` ``s`ksk ` ``sii ` `s``s`ksk i ` `s``s`ksk ` ` `s``s`ksk i ` `s``s`ksk ` `s``s`ksk ` ``sii ` `s``s`ksk i".lk2num
doAssert 149 == "` `s``s`ksk `` ``s`ksk ` ``sii ` `s``s`ksk i ` `s``s`ksk ` ` `s``s`ksk i ` `s``s`ksk ` `s``s`ksk ` ``sii ` `s``s`ksk i".lk2num
doAssert 150 == "`` ``s`ksk ` `s``s`ksk i `` ``s`ksk ``s`k```ss`s`sisk ` ` `s``s`ksk i ` `s``s`ksk ` ``sii ` `s``s`ksk i".lk2num
doAssert 151 == "` `s``s`ksk `` ``s`ksk ` `s``s`ksk i `` ``s`ksk ``s`k```ss`s`sisk ` ` `s``s`ksk i ` `s``s`ksk ` ``sii ` `s``s`ksk i".lk2num
doAssert 152 == "`` ``si`k`s``s`ksk ` ``sii ``s`k```ss`s`sisk ` ``s`k```ss`s`sisk ` `s``s`ksk ` ``sii ` `s``s`ksk i".lk2num
doAssert 153 == "`` ``s`ksk ` ` `s``s`ksk i ``s`k```ss`s`sisk ` `s``s`ksk ```s`sii``s``s`kski".lk2num
doAssert 154 == "` `s``s`ksk `` ``s`ksk ` ` `s``s`ksk i ``s`k```ss`s`sisk ` `s``s`ksk ```s`sii``s``s`kski".lk2num
doAssert 155 == "` `s``s`ksk ` `s``s`ksk `` ``s`ksk ` ` `s``s`ksk i ``s`k```ss`s`sisk ` `s``s`ksk ```s`sii``s``s`kski".lk2num
doAssert 156 == "`` ``s`ksk ``s`k```ss`s`sisk ` `s``s`ksk `` ``s`ksk ``s`k```ss`s`sisk ` `s``s`ksk ```s`sii``s``s`kski".lk2num
doAssert 157 == "` `s``s`ksk `` ``s`ksk ``s`k```ss`s`sisk ` `s``s`ksk `` ``s`ksk ``s`k```ss`s`sisk ` `s``s`ksk ```s`sii``s``s`kski".lk2num
doAssert 158 == "`` ``s`ksk ` `s``s`ksk i ` `s``s`ksk `` ``s`ksk ``s`k```ss`s`sisk ` `s``s`ksk ` ` `s``s`ksk i ` `s``s`ksk ` ``sii ` `s``s`ksk i".lk2num
doAssert 159 == "`` ``s`ksk ``s`k```ss`s`sisk ` `s``s`ksk ` `s``s`ksk `` ``s`ksk ``s`k```ss`s`sisk ` `s``s`ksk ```s`sii``s``s`kski".lk2num
doAssert 160 == "`` ``s`ksk ` `s``s`ksk ` ` `s``s`ksk i ``s`k```ss`s`sisk ```s`sii``s``s`kski".lk2num
doAssert 161 == "` `s``s`ksk `` ``s`ksk ` `s``s`ksk ` ` `s``s`ksk i ``s`k```ss`s`sisk ```s`sii``s``s`kski".lk2num
doAssert 162 == "`` ``s`ksk ` `s``s`ksk i ` ` ``sii ` `s``s`ksk i ``s`k```ss`s`sisk".lk2num
doAssert 163 == "` `s``s`ksk `` ``s`ksk ` `s``s`ksk i ` ` ``sii ` `s``s`ksk i ``s`k```ss`s`sisk".lk2num
doAssert 164 == "`` ``s`ksk ` `s``s`ksk i ` `s``s`ksk ` ` ``sii ` `s``s`ksk i ``s`k```ss`s`sisk".lk2num
doAssert 165 == "` `s``s`ksk `` ``s`ksk ` `s``s`ksk i ` `s``s`ksk ` ` ``sii ` `s``s`ksk i ``s`k```ss`s`sisk".lk2num
doAssert 166 == "`` ``s`ksk ` `s``s`ksk i ` `s``s`ksk ` `s``s`ksk ` ` ``sii ` `s``s`ksk i ``s`k```ss`s`sisk".lk2num
doAssert 167 == "` `s``s`ksk `` ``s`ksk ` `s``s`ksk i ` `s``s`ksk ` `s``s`ksk ` ` ``sii ` `s``s`ksk i ``s`k```ss`s`sisk".lk2num
doAssert 168 == "`` ``s`ksk ` `s``s`ksk i `` ``s`ksk ``s`k```ss`s`sisk ` `s``s`ksk ` ``sii ``s`k```ss`s`sisk".lk2num
doAssert 169 == "` ` `s``s`ksk i ` `s``s`ksk `` ``s`ksk ``s`k```ss`s`sisk ` ``sii ` `s``s`ksk i".lk2num
doAssert 170 == "` `s``s`ksk ` ` `s``s`ksk i ` `s``s`ksk `` ``s`ksk ``s`k```ss`s`sisk ` ``sii ` `s``s`ksk i".lk2num
doAssert 171 == "` `s``s`ksk ` `s``s`ksk ` ` `s``s`ksk i ` `s``s`ksk `` ``s`ksk ``s`k```ss`s`sisk ` ``sii ` `s``s`ksk i".lk2num
doAssert 172 == "`` ``s`ksk ` ``sii ` `s``s`ksk i `` ``si`k`s``s`ksk ```s`sii``s``s`kski ` ``sii ``s`k```ss`s`sisk".lk2num
doAssert 173 == "` `s``s`ksk `` ``s`ksk ` ``sii ` `s``s`ksk i `` ``si`k`s``s`ksk ```s`sii``s``s`kski ` ``sii ``s`k```ss`s`sisk".lk2num
doAssert 174 == "`` ``s`ksk ` `s``s`ksk i `` ``s`ksk ``s`k```ss`s`sisk ` `s``s`ksk ` `s``s`ksk ` ``sii ``s`k```ss`s`sisk".lk2num
doAssert 175 == "`` ``s`ksk ` `s``s`ksk ` ``sii ` `s``s`ksk i ` `s``s`ksk `` ``s`ksk ` `s``s`ksk i ` `s``s`ksk ```s`sii``s``s`kski".lk2num
doAssert 176 == "`` ``s`ksk ` `s``s`ksk ` `s``s`ksk ` ` `s``s`ksk i ``s`k```ss`s`sisk ```s`sii``s``s`kski".lk2num
doAssert 177 == "` `s``s`ksk `` ``s`ksk ` `s``s`ksk ` `s``s`ksk ` ` `s``s`ksk i ``s`k```ss`s`sisk ```s`sii``s``s`kski".lk2num
doAssert 178 == "`` ``si`k`s``s`ksk ```s`sii``s``s`kski `` ``s`ksk ` `s``s`ksk i ` ` ``sii ` `s``s`ksk i ``s`k```ss`s`sisk".lk2num
doAssert 179 == "` `s``s`ksk `` ``si`k`s``s`ksk ```s`sii``s``s`kski `` ``s`ksk ` `s``s`ksk i ` ` ``sii ` `s``s`ksk i ``s`k```ss`s`sisk".lk2num
doAssert 180 == "`` ``s`ksk ` `s``s`ksk ` ``sii ` `s``s`ksk i ` ` `s``s`ksk i ` `s``s`ksk ` `s``s`ksk ` ``sii ` `s``s`ksk i".lk2num
doAssert 181 == "` `s``s`ksk `` ``s`ksk ` `s``s`ksk ` ``sii ` `s``s`ksk i ` ` `s``s`ksk i ` `s``s`ksk ` `s``s`ksk ` ``sii ` `s``s`ksk i".lk2num
doAssert 182 == "`` ``s`ksk ` `s``s`ksk i `` ``si`k`s``s`ksk ` ``sii ``s`k```ss`s`sisk ` ``s`k```ss`s`sisk ` ``sii ` `s``s`ksk i".lk2num
doAssert 183 == "` `s``s`ksk `` ``s`ksk ` `s``s`ksk i `` ``si`k`s``s`ksk ` ``sii ``s`k```ss`s`sisk ` ``s`k```ss`s`sisk ` ``sii ` `s``s`ksk i".lk2num
doAssert 184 == "`` ``s`ksk ` ``sii ` `s``s`ksk i ` `s``s`ksk `` ``s`ksk ` `s``s`ksk ` ``sii ` `s``s`ksk i ` ` `s``s`ksk i ``s`k```ss`s`sisk".lk2num
doAssert 185 == "`` ``s`ksk ` `s``s`ksk ` ``sii ` `s``s`ksk i ` `s``s`ksk ` ` `s``s`ksk i ` `s``s`ksk ` `s``s`ksk ` ``sii ` `s``s`ksk i".lk2num
doAssert 186 == "`` ``s`ksk ` `s``s`ksk i `` ``s`ksk ``s`k```ss`s`sisk `` ``si`k`s``s`ksk ` ``sii ` `s``s`ksk i ` ``sii ``s`k```ss`s`sisk".lk2num
doAssert 187 == "`` ``s`ksk ` `s``s`ksk ` `s``s`ksk ` ` `s``s`ksk i ``s`k```ss`s`sisk ` `s``s`ksk ```s`sii``s``s`kski".lk2num
doAssert 188 == "` `s``s`ksk `` ``s`ksk ` `s``s`ksk ` `s``s`ksk ` ` `s``s`ksk i ``s`k```ss`s`sisk ` `s``s`ksk ```s`sii``s``s`kski".lk2num
doAssert 189 == "`` ``s`ksk ` `s``s`ksk ` `s``s`ksk ` `s``s`ksk ` ``sii ` `s``s`ksk i ` ``sii ``s`k```ss`s`sisk".lk2num
doAssert 190 == "` `s``s`ksk `` ``s`ksk ` `s``s`ksk ` `s``s`ksk ` `s``s`ksk ` ``sii ` `s``s`ksk i ` ``sii ``s`k```ss`s`sisk".lk2num
doAssert 191 == "` `s``s`ksk ` `s``s`ksk `` ``s`ksk ` `s``s`ksk ` `s``s`ksk ` `s``s`ksk ` ``sii ` `s``s`ksk i ` ``sii ``s`k```ss`s`sisk".lk2num
doAssert 192 == "`` ``s`ksk ``s`k```ss`s`sisk ` ``s`k```ss`s`sisk ` ``sii ` `s``s`ksk i".lk2num
doAssert 193 == "` `s``s`ksk `` ``s`ksk ``s`k```ss`s`sisk ` ``s`k```ss`s`sisk ` ``sii ` `s``s`ksk i".lk2num
doAssert 194 == "` `s``s`ksk ` `s``s`ksk `` ``s`ksk ``s`k```ss`s`sisk ` ``s`k```ss`s`sisk ` ``sii ` `s``s`ksk i".lk2num
doAssert 195 == "`` ``s`ksk ``s`k```ss`s`sisk ` `s``s`ksk ` ``s`k```ss`s`sisk ` ``sii ` `s``s`ksk i".lk2num
doAssert 196 == "` ` `s``s`ksk i ` `s``s`ksk ` `s``s`ksk `` ``s`ksk ``s`k```ss`s`sisk ` ``sii ` `s``s`ksk i".lk2num
doAssert 197 == "` `s``s`ksk ` ` `s``s`ksk i ` `s``s`ksk ` `s``s`ksk `` ``s`ksk ``s`k```ss`s`sisk ` ``sii ` `s``s`ksk i".lk2num
doAssert 198 == "`` ``s`ksk ``s`k```ss`s`sisk ` `s``s`ksk ` `s``s`ksk ` ``s`k```ss`s`sisk ` ``sii ` `s``s`ksk i".lk2num
doAssert 199 == "` `s``s`ksk `` ``s`ksk ``s`k```ss`s`sisk ` `s``s`ksk ` `s``s`ksk ` ``s`k```ss`s`sisk ` ``sii ` `s``s`ksk i".lk2num
doAssert 200 == "`` ``s`ksk ` `s``s`ksk i ` ` `s``s`ksk i ` `s``s`ksk ` ` `s``s`ksk i ``s`k```ss`s`sisk".lk2num
doAssert 201 == "` `s``s`ksk `` ``s`ksk ` `s``s`ksk i ` ` `s``s`ksk i ` `s``s`ksk ` ` `s``s`ksk i ``s`k```ss`s`sisk".lk2num
doAssert 202 == "`` ``s`ksk ` `s``s`ksk i ` `s``s`ksk ` ` `s``s`ksk i ` `s``s`ksk ` ` `s``s`ksk i ``s`k```ss`s`sisk".lk2num
doAssert 203 == "` `s``s`ksk `` ``s`ksk ` `s``s`ksk i ` `s``s`ksk ` ` `s``s`ksk i ` `s``s`ksk ` ` `s``s`ksk i ``s`k```ss`s`sisk".lk2num
doAssert 204 == "`` ``s`ksk ``s`k```ss`s`sisk `` ``s`ksk ` ``sii ` `s``s`ksk i ` `s``s`ksk ```s`sii``s``s`kski".lk2num
doAssert 205 == "` `s``s`ksk `` ``s`ksk ``s`k```ss`s`sisk `` ``s`ksk ` ``sii ` `s``s`ksk i ` `s``s`ksk ```s`sii``s``s`kski".lk2num
doAssert 206 == "`` ``si`k`s``s`ksk ` ` ``sii ` `s``s`ksk i ``s`k```ss`s`sisk ` ``s`k```ss`s`sisk ` `s``s`ksk ` ``sii ` `s``s`ksk i".lk2num
doAssert 207 == "`` ``s`ksk ``s`k```ss`s`sisk ` `s``s`ksk `` ``s`ksk ` ``sii ` `s``s`ksk i ` `s``s`ksk ```s`sii``s``s`kski".lk2num
doAssert 208 == "`` ``s`ksk ` `s``s`ksk `` ``s`ksk ``s`k```ss`s`sisk ` ``sii ` `s``s`ksk i ```s`sii``s``s`kski".lk2num
doAssert 209 == "` `s``s`ksk `` ``s`ksk ` `s``s`ksk `` ``s`ksk ``s`k```ss`s`sisk ` ``sii ` `s``s`ksk i ```s`sii``s``s`kski".lk2num
doAssert 210 == "` `s``s`ksk ` `s``s`ksk `` ``s`ksk ` `s``s`ksk `` ``s`ksk ``s`k```ss`s`sisk ` ``sii ` `s``s`ksk i ```s`sii``s``s`kski".lk2num
doAssert 211 == "`` ``si`k`s``s`ksk ```s`sii``s``s`kski `` ``s`ksk ``s`k```ss`s`sisk ` `s``s`ksk ` ``s`k```ss`s`sisk ` ``sii ` `s``s`ksk i".lk2num
doAssert 212 == "`` ``s`ksk ` ``sii ` `s``s`ksk i ` `s``s`ksk ` `s``s`ksk `` ``s`ksk ``s`k```ss`s`sisk ` `s``s`ksk ```s`sii``s``s`kski".lk2num
doAssert 213 == "` `s``s`ksk `` ``s`ksk ` ``sii ` `s``s`ksk i ` `s``s`ksk ` `s``s`ksk `` ``s`ksk ``s`k```ss`s`sisk ` `s``s`ksk ```s`sii``s``s`kski".lk2num
doAssert 214 == "`` ``s`ksk ` `s``s`ksk i `` ``si`k`s``s`ksk ` ``sii ``s`k```ss`s`sisk `` ``s`ksk ` `s``s`ksk ` ``sii ` `s``s`ksk i ```s`sii``s``s`kski".lk2num
doAssert 215 == "`` ``s`ksk ` `s``s`ksk ` ``sii ` `s``s`ksk i `` ``si`k`s``s`ksk ```s`sii``s``s`kski ` ``sii ``s`k```ss`s`sisk".lk2num
doAssert 216 == "` ``s`k```ss`s`sisk ` `s``s`ksk ` `s``s`ksk ` ``sii ` `s``s`ksk i".lk2num
doAssert 217 == "` `s``s`ksk ` ``s`k```ss`s`sisk ` `s``s`ksk ` `s``s`ksk ` ``sii ` `s``s`ksk i".lk2num
doAssert 218 == "` `s``s`ksk ` `s``s`ksk ` ``s`k```ss`s`sisk ` `s``s`ksk ` `s``s`ksk ` ``sii ` `s``s`ksk i".lk2num
doAssert 219 == "` `s``s`ksk ` `s``s`ksk ` `s``s`ksk ` ``s`k```ss`s`sisk ` `s``s`ksk ` `s``s`ksk ` ``sii ` `s``s`ksk i".lk2num
doAssert 220 == "`` ``s`ksk ` ``sii ` `s``s`ksk i ` `s``s`ksk `` ``s`ksk ` `s``s`ksk i ` ``sii ``s`k```ss`s`sisk".lk2num
doAssert 221 == "` `s``s`ksk `` ``s`ksk ` ``sii ` `s``s`ksk i ` `s``s`ksk `` ``s`ksk ` `s``s`ksk i ` ``sii ``s`k```ss`s`sisk".lk2num
doAssert 222 == "` `s``s`ksk ` `s``s`ksk `` ``s`ksk ` ``sii ` `s``s`ksk i ` `s``s`ksk `` ``s`ksk ` `s``s`ksk i ` ``sii ``s`k```ss`s`sisk".lk2num
doAssert 223 == "` `s``s`ksk ` `s``s`ksk ` `s``s`ksk `` ``s`ksk ` ``sii ` `s``s`ksk i ` `s``s`ksk `` ``s`ksk ` `s``s`ksk i ` ``sii ``s`k```ss`s`sisk".lk2num
doAssert 224 == "`` ``s`ksk ` ``s`k```ss`s`sisk ` `s``s`ksk i ` `s``s`ksk ` ``sii ``s`k```ss`s`sisk".lk2num
doAssert 225 == "` ` `s``s`ksk i `` ``s`ksk ``s`k```ss`s`sisk ` `s``s`ksk ` ``sii ` `s``s`ksk i".lk2num
doAssert 226 == "` `s``s`ksk ` ` `s``s`ksk i `` ``s`ksk ``s`k```ss`s`sisk ` `s``s`ksk ` ``sii ` `s``s`ksk i".lk2num
doAssert 227 == "` `s``s`ksk ` `s``s`ksk ` ` `s``s`ksk i `` ``s`ksk ``s`k```ss`s`sisk ` `s``s`ksk ` ``sii ` `s``s`ksk i".lk2num
doAssert 228 == "`` ``s`ksk ` ``sii ` `s``s`ksk i ` `s``s`ksk `` ``s`ksk ` `s``s`ksk i ` `s``s`ksk ` ``sii ``s`k```ss`s`sisk".lk2num
doAssert 229 == "` `s``s`ksk `` ``s`ksk ` ``sii ` `s``s`ksk i ` `s``s`ksk `` ``s`ksk ` `s``s`ksk i ` `s``s`ksk ` ``sii ``s`k```ss`s`sisk".lk2num
doAssert 230 == "` `s``s`ksk ` `s``s`ksk `` ``s`ksk ` ``sii ` `s``s`ksk i ` `s``s`ksk `` ``s`ksk ` `s``s`ksk i ` `s``s`ksk ` ``sii ``s`k```ss`s`sisk".lk2num
doAssert 231 == "`` ``s`ksk ` `s``s`ksk ` `s``s`ksk ` `s``s`ksk ` ``sii ` `s``s`ksk i ` `s``s`ksk ` ` `s``s`ksk ` ``sii ` `s``s`ksk i ` `s``s`ksk i".lk2num
doAssert 232 == "`` ``s`ksk ` ``s`k```ss`s`sisk ` `s``s`ksk i ` `s``s`ksk ` `s``s`ksk ` ``sii ``s`k```ss`s`sisk".lk2num
doAssert 233 == "` `s``s`ksk `` ``s`ksk ` ``s`k```ss`s`sisk ` `s``s`ksk i ` `s``s`ksk ` `s``s`ksk ` ``sii ``s`k```ss`s`sisk".lk2num
doAssert 234 == "`` ``s`ksk ` ` `s``s`ksk i ``s`k```ss`s`sisk ` `s``s`ksk ` ` `s``s`ksk i ` `s``s`ksk ` ``sii ` `s``s`ksk i".lk2num
doAssert 235 == "` `s``s`ksk `` ``s`ksk ` ` `s``s`ksk i ``s`k```ss`s`sisk ` `s``s`ksk ` ` `s``s`ksk i ` `s``s`ksk ` ``sii ` `s``s`ksk i".lk2num
doAssert 236 == "`` ``s`ksk ` ``sii ` `s``s`ksk i ` `s``s`ksk `` ``s`ksk ` `s``s`ksk i ` `s``s`ksk ` `s``s`ksk ` ``sii ``s`k```ss`s`sisk".lk2num
doAssert 237 == "` `s``s`ksk `` ``s`ksk ` ``sii ` `s``s`ksk i ` `s``s`ksk `` ``s`ksk ` `s``s`ksk i ` `s``s`ksk ` `s``s`ksk ` ``sii ``s`k```ss`s`sisk".lk2num
doAssert 238 == "`` ``s`ksk ` `s``s`ksk ` `s``s`ksk `` ``s`ksk ``s`k```ss`s`sisk ` ``sii ` `s``s`ksk i ` `s``s`ksk ```s`sii``s``s`kski".lk2num
doAssert 239 == "` `s``s`ksk `` ``s`ksk ` `s``s`ksk ` `s``s`ksk `` ``s`ksk ``s`k```ss`s`sisk ` ``sii ` `s``s`ksk i ` `s``s`ksk ```s`sii``s``s`kski".lk2num
doAssert 240 == "`` ``s`ksk ``s`k```ss`s`sisk `` ``s`ksk ` `s``s`ksk ` ``sii ` `s``s`ksk i ```s`sii``s``s`kski".lk2num
doAssert 241 == "` `s``s`ksk `` ``s`ksk ``s`k```ss`s`sisk `` ``s`ksk ` `s``s`ksk ` ``sii ` `s``s`ksk i ```s`sii``s``s`kski".lk2num
doAssert 242 == "`` ``s`ksk ` `s``s`ksk i ` ` `s``s`ksk i ` `s``s`ksk ` `s``s`ksk ` ` `s``s`ksk i ``s`k```ss`s`sisk".lk2num
doAssert 243 == "` ` `s``s`ksk ` ``sii ` `s``s`ksk i ``s`k```ss`s`sisk".lk2num
doAssert 244 == "` `s``s`ksk ` ` `s``s`ksk ` ``sii ` `s``s`ksk i ``s`k```ss`s`sisk".lk2num
doAssert 245 == "` `s``s`ksk ` `s``s`ksk ` ` `s``s`ksk ` ``sii ` `s``s`ksk i ``s`k```ss`s`sisk".lk2num
doAssert 246 == "`` ``s`ksk ``s`k```ss`s`sisk ` `s``s`ksk ` ` ``sii ` `s``s`ksk i ``s`k```ss`s`sisk".lk2num
doAssert 247 == "`` ``si`k`s``s`ksk ` ``sii ` `s``s`ksk i ` ` `s``s`ksk ` ``sii ` `s``s`ksk i ``s`k```ss`s`sisk".lk2num
doAssert 248 == "` `s``s`ksk `` ``si`k`s``s`ksk ` ``sii ` `s``s`ksk i ` ` `s``s`ksk ` ``sii ` `s``s`ksk i ``s`k```ss`s`sisk".lk2num
doAssert 249 == "`` ``s`ksk ``s`k```ss`s`sisk ` `s``s`ksk ` `s``s`ksk ` ` ``sii ` `s``s`ksk i ``s`k```ss`s`sisk".lk2num
doAssert 250 == "`` ``s`ksk ` `s``s`ksk i ` ``s`k```ss`s`sisk ` `s``s`ksk ` ``sii ` `s``s`ksk i".lk2num
doAssert 251 == "` `s``s`ksk `` ``s`ksk ` `s``s`ksk i ` ``s`k```ss`s`sisk ` `s``s`ksk ` ``sii ` `s``s`ksk i".lk2num
doAssert 252 == "`` ``s`ksk ` ` `s``s`ksk i ``s`k```ss`s`sisk ` `s``s`ksk ` ``sii ``s`k```ss`s`sisk".lk2num
doAssert 253 == "` `s``s`ksk `` ``s`ksk ` ` `s``s`ksk i ``s`k```ss`s`sisk ` `s``s`ksk ` ``sii ``s`k```ss`s`sisk".lk2num
doAssert 254 == "`` ``s`ksk ` `s``s`ksk i ` `s``s`ksk ` `s``s`ksk ` ``s`k```ss`s`sisk ` `s``s`ksk ` ``sii ` `s``s`ksk i".lk2num
doAssert 255 == "`` ``s`ksk ``s`k```ss`s`sisk `` ``s`ksk ` `s``s`ksk ` ``sii ` `s``s`ksk i ` `s``s`ksk ```s`sii``s``s`kski".lk2num
doAssert 256 == "```sii```sii``s``s`kski".lk2num
