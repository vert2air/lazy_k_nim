import ../../core/core
import ../../core/parse
import ../../core/goedel_num

build_gn_analyze_table()
echo "gn_rank_sum : ", gn_rank_sum
echo "gn_rank_cum : ", gn_rank_cum
echo "gn_struct_bound : ", gn_struct_bound
echo "gn_struct : ", gn_struct

let goedel_number_table = [
  "i",      # 0
  "k",      # 1
  "s",      # 2

  "`ii",    # 3  (1, 1) 始まり
  "`ik",    # 4
  "`is",    # 5
  "`ki",    # 6
  "`kk",    # 7
  "`ks",    # 8
  "`si",    # 9
  "`sk",    # 10
  "`ss",    # 11    (1, 1) 最後

  "`i`ii",  # 12    (1, 2) 始まり
  "`i`ik",
  "`i`is",
  "`i`ki",
  "`i`kk",
  "`i`ks",
  "`i`si",
  "`i`sk",
  "`i`ss",  # 20
  "`k`ii",  # 21
  "`k`ik",
  "`k`is",
  "`k`ki",
  "`k`kk",
  "`k`ks",
  "`k`si",
  "`k`sk",
  "`k`ss",  # 29
  "`s`ii",  # 30
  "`s`ik",
  "`s`is",
  "`s`ki",
  "`s`kk",
  "`s`ks",
  "`s`si",
  "`s`sk",
  "`s`ss",  # 38    (1, 2) 最後

  "``iii",  # 39    (2, 1) 最初
  "``iik",
  "``iis",
  "``iki",
  "``ikk",
  "``iks",
  "``isi",
  "``isk",
  "``iss",  # 47
  "``kii",  # 48
  "``kik",
  "``kis",
  "``kki",
  "``kkk",
  "``kks",
  "``ksi",
  "``ksk",
  "``kss",  # 56
  "``sii",  # 57
  "``sik",
  "``sis",
  "``ski",
  "``skk",
  "``sks",
  "``ssi",
  "``ssk",
  "``sss",  # 65    (2, 1) last


  "`i`i`ii",  # 66    (1, 3) 始まり
  "`i`i`ik",
  "`i`i`is",
  "`i`i`ki",
  "`i`i`kk",
  "`i`i`ks",
  "`i`i`si",
  "`i`i`sk",
  "`i`i`ss",  # 74
  "`i`k`ii",  # 75
  "`i`k`ik",
  "`i`k`is",
  "`i`k`ki",
  "`i`k`kk",
  "`i`k`ks",
  "`i`k`si",
  "`i`k`sk",
  "`i`k`ss",  # 83
  "`i`s`ii",  # 84
  "`i`s`ik",
  "`i`s`is",
  "`i`s`ki",
  "`i`s`kk",
  "`i`s`ks",
  "`i`s`si",
  "`i`s`sk",
  "`i`s`ss",  # 92

  "`i``iii",  # 93
  "`i``iik",
  "`i``iis",
  "`i``iki",
  "`i``ikk",
  "`i``iks",
  "`i``isi",
  "`i``isk",
  "`i``iss",
  "`i``kii",  # 102
  "`i``kik",
  "`i``kis",
  "`i``kki",
  "`i``kkk",
  "`i``kks",
  "`i``ksi",
  "`i``ksk",
  "`i``kss",
  "`i``sii",  # 111
  "`i``sik",
  "`i``sis",
  "`i``ski",
  "`i``skk",
  "`i``sks",
  "`i``ssi",
  "`i``ssk",
  "`i``sss",  # 119

]

for ix in 0 ..< goedel_number_table.len:
  var nameMng = NameManager(unlam_style: true)
  let unlam = goedel_num_to_expr(ix).toNamedString(nameMng).val
  doAssert unlam == goedel_number_table[ix]
  let (gn, _) = expr_to_goedel_num goedel_number_table[ix].readLazyK.exp
  doAssert gn.int == ix
