import
  ../command/stat,
  std/algorithm,
  std/strformat,
  std/strutils,
  std/tables,
  lambda_data,
  core

type

  ListPart* = enum
    lpCar, lpCdr, lpCons

  LazyKFile* = ref object
    # コメントを除いた、Lazy K のプログラムを保持。
    contents: string
    # ファイル名。エラーメッセージ用。
    file_name: string
    # line_no[i] 行目先頭は、contents の line_head[i] 番目の文字。
    line_head: seq[int]
    line_no: seq[int]

  LinesData = object of RootObj
    source: string

  DirectString = object of LinesData
    contents: string

  CodePath = object of LinesData
    path: string

method make_iter(input: LinesData): iterator (): string =
  result = iterator (): string = yield "dummy"

method make_iter(input: DirectString): iterator (): string =
  result = iterator (): string =
    for s in input.contents.splitLines:
      yield s

method make_iter(input: CodePath): iterator (): string =
  result = iterator (): string =
    block:
      var f: File = open(input.path, FileMode.fmRead)
      defer:
        close(f)
      while not f.endOfFile:
        yield f.readLine

proc make_line_head_no(char_to_line: ref OrderedTable): (seq[int], seq[int]) =
  var line_head: seq[int] = @[]
  var line_no: seq[int] = @[]
  for lno in char_to_line.keys:
    line_head.add(char_to_line[lno])
    line_no.add(lno)
  return (line_head, line_no)

proc scan_LazyKData(data: LinesData): LazyKFile =
  # '#' で始まるコメントを含む文字列を受取り、
  # 何文字目が何行目の何文字目かの情報と共に、
  # コメントを除いた文字列を纏めた LazyKFile を返す。
  let char_to_line = new OrderedTable[int, int]
  var contents = ""
  var cur_line: int = 0
  let iter = make_iter(data)
  for line in iter():
    cur_line += 1
    var line_trimmed: string = line
    let comment_idx: int = line_trimmed.find('#')
    if comment_idx >= 0:
      line_trimmed = line_trimmed[0 ..< comment_idx]
    if line_trimmed.len > 0:
      char_to_line[cur_line] = contents.len
      contents &= line_trimmed
  let (line_head, line_no) = make_line_head_no(char_to_line)
  return LazyKFile(contents: contents, file_name: data.source,
                   line_head: line_head, line_no: line_no)

proc scan_LazyKString*(contents: string,
                       title: string = "(direct text)"): LazyKFile =
  scan_LazyKData(DirectString(source: title, contents: contents))

proc scan_LazyKFile*(file_name: string): LazyKFile =
  scan_LazyKData(CodePath(source: file_name, path: file_name))

proc `[]`*(lf: LazyKFile, index: int): char = lf.contents[index]

proc len*(lf: LazyKFile): int = lf.contents.len

proc pos*(tp: LazyKFile, index: int): string =
  let idx = upperBound(tp.line_head, index)
  if idx < tp.line_head.len:
    let lno = tp.line_no[idx - 1]
    let col = index - tp.line_head[idx - 1] + 1
    return fmt"{tp.file_name}({lno}:{col})"
  else:
    return fmt"{tp.file_name}(at EOF)"

iterator interpreter*(prog, input: LamExpr, debug: DebugSupport):
          (ListPart, LamExpr) =
  ## Lazy Kのプログラムと入力を受取り、
  ## イテレータとして、順次car, cdrのcar, cdrのcdrのcar, と返す。
  ## 無限に続く可能性があるので、一度に全てを返せる保障はない。
  ## debug.prog_dot が正数の場合、
  ##   beta簡約 prog_dot[0] 回毎に、「*」を表示する。
  ##   beta簡約 内部での prog_dot[1] 回毎に、「.」を表示する。
  ##   car 取り出し時に、car, cdr の文字数を表示する。
  ## debug.prog_dot = 0 なら、いずれも表示しない。
  var prog_count = debug.prog_dot[0]
  var lam = (prog * input).toLambda
  while true:
    if lam.isCons:
      # \ ((1  * car) * cdr) の形だった。
      let (car, cdr) = lam.decons
      if debug.verbose:
        stderr.writeLine "(car, cdr, cdr.maxDepth, " &
          "cdr.maxLamDepth, cdr.maxAppDepth).len = " &
          fmt"({car.toString.len}, {cdr.toString.len}, {cdr.stat.maxDepth}, " &
          fmt"{cdr.stat.maxLamDepth}, {cdr.stat.maxAppDepth})"
      yield (lpCar, car)
      lam = cdr
      prog_count = debug.prog_dot[0]
    else:
      prog_count -= 1
      if prog_count == 0 and debug.prog_dot[0] > 0:
        stderr.write("*")  # 進行状況を見るために「*」を表示。
        prog_count = debug.prog_dot[0]
      case lam.kind:
      of lkVar, lkName, lkJot:
        break # 想定外の値が残った。終了。
      of lkAbst, lkApp:
        let applied = lam.beta_red(debug)
        if not applied.done:
          break  # もう変化しなかった。終了。
        lam = applied.val   # 一段階進めた値で。次へ。
      of lkIn:
        # 入力を確定させて、再判定。
        lam = get_input(lam.in_idx, debug)
  yield (lpCons, lam)
