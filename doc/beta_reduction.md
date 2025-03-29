# beta_reduction

ラムダ式をベータ簡約

## コマンド形式

beta_reduction [表示形式オプション] {-e:<ラムダ式>|<ファイル名>}

## 表示形式オプション
* ラムダ抽象で導入された変数にどのように名前を与えるか。以下のいずれかを排他的に指定。
  * -i, --policy-index     <br> de Bruijn Index で表示。default。
  * -s, --policy-singe-use <br> 各ラムダ抽象にバラバラに変数名を割り振る。poolで指定した変数名を使い切ったら、de Bruijn Index で表示。
  * -l, --policy-level     <br> ラムダ抽象の深さ毎に変数名を割り振る。poolで指定した変数の個数より深いラムダ抽象で導入された変数は、de Bruijn Index で表示。
  * -m, --policy-minimum   <br> 既存の変数名をshadowingしない限り変数名を使いまわす。poolで指定した変数名を使い切ったら、de Bruijn Index で表示。
* -p:<変数名>, --pool:<変数名> <br> 変数名のpoolを文字列で指定。例えば、--policy-single-use ではラムダ抽象が現れる度に --pool で指定した文字列の先頭から 1文字ずつ消費していく。' ', '_', '#' は、変数名を与えず、de Bruijn Index で表示することを指定。defaultは、x, y, z, a .. w, X, Y, Z, A .. W かつ、iksIKS は除外。

## 説明

-eオプションで直接与えられるか、<ファイル名> で示されるファイルに格納された
ラムダ式に対して、Lazy Kの組み込み関数は、ラムダ式に置き換え、ベータ簡約し、
表示形式オプションで指定した条件で、簡約結果を表示する。

