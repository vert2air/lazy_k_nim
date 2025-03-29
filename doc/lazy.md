# lazy

Lazy K インタプリタ

## コマンド形式

lazy [-d[<頻度_1>],[<頻度_2>]] [-v] [--max:<最大byte数>] <ファイル名>

## 説明

<ファイル名> のファイルに格納されている Lazy K のソースコードを実行する。
入力は、標準入力から受け取る。
出力は、標準出力へ出力する。

* -d:<頻度_1>,<頻度_2> <br> debug用に進捗状態を示す為に、最外最左のbeta簡約を<頻度_1>回実施する度に"*"を、その先のbeta簡約を<頻度_2>回実施する度に"."を、標準エラー出力に表示する。
* -v <br> debug用の出力ログを、標準エラー出力に出力する。
* --max:<最大byte数> <br> <最大byte数> byte を出力した後、インタプリタを終了する。無限に出力するプログラム等での使用を想定。

## 例

入力を 2byte 受取り、その合計を 1byte で出力する例。

```
$ echo -ne '\x30\x08' | lazy lazyk_code/add_A_B.lazy | od -tx1
0000000 38
0000001
```

入力を必要としない Lazy K コードの実行。

```
$ ./command/lazy.exe --max:6 lazyk_code/prime_numbers.lazy
2 3 5
```

入力を必要としない Lazy K コードの実行。
進捗を示す*と.を表示しながら、6文字出力した時点で終了。

```
$ ./command/lazy.exe -d:1,20 --max:6 lazyk_code/prime_numbers.lazy
*..*2*.... *.3*............................. *.............5*...................
................................................................................
.......................................
```

進捗の*,.に加え、開始終了時刻、byte毎の出力時間などのdebug情報も出力。

```
$ ./command/lazy.exe -d:1,20 -v --max:6 lazyk_code/prime_numbers.lazy
fun (539): `k````sii``s`k`s``s`k```sii``s``s`ks``s`k`s`ks``s`k`s``s`ks```ss`s``s
`ksk`kk``s``s`ks``s`kk``s`ks``s``s`ks``s`kk``s`ks``s``s`ks``s`kk``sii`k``si`kk`k
``s`k`s``s`ks``s`k`si``s`kk``s`k```s``s`ksk``s``s`kski````s``siii``s``s`kski`s``
s`ksk``si`k`ki``s`kkk`k``s`kk``s``si`k``s``s``s``s```ssk``si`k`ki`k`````s``s`ksk
i``s``s`ksk``s``s`kski``s`k`s``si`k`kik`kk`kk``s``s`ks``s`k`si``s`kk``s`k`s``s`k
sk``si`kk`k`k`ki``s``s`ks``s`k`si```ss`si`kk``s`kk``s`k`s``s`ksk``si`k`ki`k`k`ki
`k`ki``si`kk``s`k`s`k``s`k`s``si`k``s`k``s``s`kski```s``siii``s``s`kskik``s``s`k
s``s`kk``sii`k``si`k`ki`````sii``s`k`s``s`ks``s`k`s``s``si`kk`ki```ss`s``s`ks``s
`kk``s`ks``s`k`sik`kk``s``s`ks``s`k`s`ks``s`k`s`kk``s``s`ks``s`kk``sii`k`s``s`ks
k`k``s``s`ks``s`k`s``s``si`kk`ki``s`kk``s`k```sii``s`k`s``s`ks``s`k`s`k``s``s`ks
``s`kk``s`ks``s`k`sik`kk``s``s`ks``s`kk``s`k``si`kk``si`kk`k``si`kk``s``s`ks``s`
k`s`ks``s`k`s`kk``s``s`ks``s`kk``sii`k``si`k`ki`k`k``si`k`ki``s`k``sii``s`k`s`k`
`si`k`ki``s``s`ks``s`kk``si`k``s`k`s``si`k`kik`k``s`k`s``si`kk``s`kk``sii`k``si`
k`ki``s``s`kski```sii``s`k``s`k`s``si`k`kik``sii
oprd (5):  input(0)
start_time : 2025-03-23T12:04:26+09:00
*..*(car, cdr).len = (204, 7728)
50(=0x32)--'2' @2025-03-23T12:04:27+09:00 0.508 [s]
2*....(car, cdr).len = (132, 59574)
32(=0x20)--' ' @2025-03-23T12:04:28+09:00 1.081 [s]
 *.(car, cdr).len = (208, 11638)
51(=0x33)--'3' @2025-03-23T12:04:28+09:00 1.815 [s]
3*.............................(car, cdr).len = (132, 79148)
32(=0x20)--' ' @2025-03-23T12:04:32+09:00 5.667 [s]
 *.............(car, cdr).len = (216, 15556)
53(=0x35)--'5' @2025-03-23T12:04:36+09:00 9.211 [s]
5*..............................................................................
............................................................(car, cdr).len = (13
2, 98762)
32(=0x20)--' ' @2025-03-23T12:04:59+09:00 32.07 [s]
 Reached to max limit of output bytes
end_time : 2025-03-23T12:04:59+09:00
exec_time : 32.074 [s]
```
