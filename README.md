# Lazy K interpreter and tools for lambda calculus

## Status: Archived / No longer maintained
このリポジトリはアーカイブとして残していますが、今後のメンテナンス予定はありません。
nimで書いたアプリのバイナリが、
ウィルスチェッカーで削除されるようになってしまいました。
後継は、vert2air/lazy_k_haskell です。

"Let them use AI if they have no Japanese!"

All files are written in UTF-8 code.
Add Japanese fonts if necessary.
I like Myrica M font.

というわけで、基本的に文書やコメントは、日本語で書きます。

Lazy Kのインタプリタ と ラムダ計算の為のツール群 です。

## Install

他のパッケージの利用を atlas で管理し、その版数管理に git submodule を使用しています。
サブモジュールを含めたインストールが必要です。

```
git clone --recurse-submodules https://github.com/vert2air/lazy_k_nim
cd lazy_k_nim
```

## Build

### Lazy Kインタプリタとその他ツールのBuild

最適化等を指定しないと、とても遅いです。
また、nimly を使っているため、--maxLoopIterationsVM オプションを使わないと、
コンパイルエラーとなります。
纏めてbuildするスクリプトを実行します。

```
./command/build.sh
```

## 実行

各コマンドの説明は、```doc/*.md``` に記述あります。

### Lazy Kインタプリタの実行

#### 入力が不要な Lazy K プログラムの実行例

素数を順に出力するプログラムです。
どんどん遅くなりますが、無限に出力するので、
適当なところで Ctrl-C 等で止めてください。

```
./command/lazy lazyk_code/prime_numbers.lazy
2 3 5 7 
```

指定文字数を出力した後に停止させる場合、--maxオプションが使えます。
この例だと、8文字出力後に停止します。72秒ぐらい掛かります。

```
./command/lazy --max:8 lazyk_code/prime_numbers.lazy
2 3 5 7 
```

-v オプションで、debug目的のログが、標準エラーに出力されます。

-d1,20 オプションで、beta簡約の進捗状況を確認する目的の「\*」や「.」が、
標準エラーに出力されます。1 と 20 は、「\*」と「.」の出力頻度を指定します。

#### 入力が必要な Lazy K プログラムの実行例。

入力の byte 列の生成は、echo を -ne オプション付きで使うと簡単です。
出力の byte 列の確認は、od -c -tx1 を使うと簡単です。

```
$ echo -ne '\x07\x30' | \
  ./command/lazy lazyk_code/add_A_B.lazy | \
  od -c -tx1
0000000   7
         37
0000001
```

## Test

nimly を使っているため、--maxLoopIterationsVM オプションを使わないと、
テストプログラムもコンパイルエラーとなります。
が、testament で、コンパイルオプションを指定する方法が不明です。

そこで、各プログラムファイルを個別に --maxLoopIterationsVM オプション付きでコンパイルし、
生成された実行ファイルを実行します。
こちらも纏めてbuildするスクリプトを実行します。

```
./tests/dir1/build.sh
```

エラーメッセージが出ないことを確認することで、テストの成功を確認します。
引数無しで個々の tests/dir1/ 配下のコマンドを実行してください。

## License

サブモジュールの各パッケージは、それぞれのライセンスに従います。

lazyk_code/ ディレクトリ配下の Lazy K プログラムは、
他のサイトからコピーしたものがあります。
コピー部分を含むテキストファイルは、冒頭に参照先の情報があります。
これらのファイルのライセンスは参照サイトのポリシーに従います。

このリポジトリに含まれる上記以外のファイルは、MIT ライセンスに従います。
