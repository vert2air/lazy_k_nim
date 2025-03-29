import
  std/parseopt,
  std/strformat,
  ../core/parse,
  ../core/core

var target_expr: string = ""
var target_file: string = ""
var unlam_style: bool = false
var policy: pk_policy_kind = pk_index
var pool: seq[char] = toPool(
  "xyz" & "abcdefgh" & "j" & "lmnopqr" & "tuvw" &
  "XYZ" & "ABCDEFGH" & "J" & "LMNOPQR" & "TUVW")

for kind, key, val in getopt():
  case kind
  of cmdEnd: break
  of cmdShortOption:
    case key:
    of "c": unlam_style = false
    of "u": unlam_style = true
    of "i": policy = pk_index
    of "s": policy = pk_single_use
    of "l": policy = pk_level
    of "m": policy = pk_minimum
    of "p": pool = toPool(val)
    of "e":
      # beta簡約対象のラムダ式をコマンドラインで直接指定。
      target_expr = val
    else:
      stderr.writeLine fmt"Unknonw option: {key}"
      quit(1)
  of cmdLongOption:
    case key
    of "CC":       unlam_style = false
    of "unlambda": unlam_style = true
    of "policy-index":      policy = pk_index
    of "policy-single-use": policy = pk_single_use
    of "policy-level":      policy = pk_level
    of "policy-minimum":    policy = pk_minimum
    of "pool": pool = toPool(val)
    of "expr":
      # beta簡約対象のラムダ式をファイルから読み込む。
      target_file = val
    else:
      stderr.writeLine fmt"Unknonw option: --{key}"
      quit(1)
  of cmdArgument:
    target_file = key

if target_expr == "":
  var f: File = open(target_file , FileMode.fmRead)
  defer:
    close(f)
  target_expr = f.readAll
  
var nameMng = NameManager(policy: policy, name_pool: pool,
                          unlam_style: unlam_style)
echo target_expr.readLazyK.exp.toLambda.beta_red_loop.val.
        toNamedString(nameMng).val
