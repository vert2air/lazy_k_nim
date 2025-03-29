import
  # nimprof,
  std/parseopt,
  std/strformat,
  strutils,
  std/times,
  ../core/core, ../core/parse, ../core/lambda_data, ../core/lazyk_parts

var debug = DebugSupport()
var arg_files: seq[string] = @[]
for kind, key, val in getopt():
  case kind
  of cmdEnd: break
  of cmdShortOption:
    if key == "d":
      # 進捗状況の「*/.」を表示
      var ix = 0
      for s in val.split(","):
        if s.len > 0:
          debug.prog_dot[ix] = s.parseInt
        ix += 1
    elif key == "v":
      debug.verbose = true
    else:
      stderr.writeLine fmt"Unknown option: -{key}"
      quit(1)
  of cmdLongOption:
    if key == "max": debug.max_car = val.parseInt # max_car byte出力で終了
    else:
      stderr.writeLine fmt"Unknown option: --{key}"
      quit(1)
  of cmdArgument:
    arg_files.add(key)

let fun: LamExpr = readLazyKFile(arg_files[0])
let oprd: LamExpr = input(0)
if debug.verbose:
  var nameMng_f = NameManager(unlam_style: true)
  let fun_unlam: string = fun.toNamedString(nameMng_f).val
  var nameMng_o = NameManager(unlam_style: true)
  let oprd_unlam: string = oprd.toNamedString(nameMng_o).val
  stderr.writeLine fmt"fun ({(fun_unlam.len + 1) div 2}): {fun_unlam}"
  stderr.writeLine fmt"oprd ({(oprd_unlam.len + 1) div 2}): {oprd_unlam}"

var remain: LamExpr
if debug.verbose:
  stderr.writeLine fmt"start_time : {now()}"
let start_time = cputime()
var car_count = 0
for (part, next_car) in interpreter(fun, oprd, debug):
  # 出力の car を1つずつ処理
  if part != lpCar:
    # car が取れなかった
    remain = next_car
    if debug.verbose:
      let remain_string = remain.toString
      let initial_part = remain_string[0 ..< min(500, remain_string.len)]
      stderr.writeLine fmt"Cannot get car."
      stderr.writeLine fmt"Remains ({remain_string.len}):"
      stderr.writeLine fmt"        {initial_part}"
    break
  # car を数値に変換
  let out_char = next_car.beta_red_loop(debug).val.get_number
  if out_char < 0:
    if debug.verbose:
      # 負の数になることはない筈。エラー表示して、debugの為継続。
      stderr.writeLine fmt"{out_char} -- 'error'"
  elif out_char > 255:
    if debug.verbose:
      # 256以上は終了とみなされる。終了。
      stderr.writeLine fmt"{out_char} -- 'End of File'"
    break
  else:
    if debug.verbose:
      # 正常な出力。文字としても表示。
      stderr.writeLine fmt"{out_char}(=0x{out_char:02x})--'{chr(out_char)}'" &
                      fmt" @{now()} {cputime() - start_time} [s]"
    # Debugでなく、本物の出力。
    stdout.write chr(out_char)
  car_count += 1
  if debug.max_car >= 0 and car_count >= debug.max_car:
    if debug.verbose:
      stderr.writeLine "Reached to max limit of output bytes"
    break
if debug.verbose:
  stderr.writeLine fmt"end_time : {now()}"
  stderr.writeLine fmt"exec_time : {cputime() - start_time} [s]"
