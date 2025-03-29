# stat

ラムダ式の構成要素の統計情報を表示

## コマンド形式

stat {-e:<ラムダ式>|<ファイル名>}

## 説明

-eオプションで直接与えられるか、<ファイル名> で示されるファイルに格納された
ラムダ式に対して、構成要素の統計情報を表示する。

関数適用の深さは、二分木表現にした場合を基準にカウントする。
よって、xz(yz) は、深さ 2 となる。
```
     app
    /   \
  app    app
 /  \    /  \
x    z  y    z
```

* Max Depth     <br> ラムダ抽象と関数適用の両方をカウントして、最大の深さ。
  * Abst. Depth <br> ラムダ抽象のみをカウントして、最大の深さ。 
  * App. Depth  <br> 関数適用のみをカウントして、最大の深さ。
* Count:
  * Abst.       <br> ラムダ抽象の出現回数。
  * Index var.  <br> bindされた変数の出現回数。
  * I           <br> Lazy K の I (= \x.x) の出現回数。
  * K           <br> Lazy K の K (= \xy.x) の出現回数。
  * S           <br> Lazy K の S (= \xyz.xz(yz)) の出現回数。
  * iota        <br> Lazy K の Iota形式の i の出現回数。
  * Jot         <br> Lazy K の Jot の 0 と 1 の出現回数の合計。
    * 0         <br> Lazy K の Jot の 0 の出現回数。
    * 1         <br> Lazy K の Jot の 1 の出現回数。
  * Free Variables <br> 以降は、自由変数の統計情報。
    * index 1   <br> de Bruijn Index で示された自由変数の出現回数。
    * index 2   <br> de Bruijn Index 毎に表示。
    * named 'x' <br> 名前付きの自由変数の出現回数。
    * named 'y' <br> 名前毎に表示。

## example

ラムダ式が書かれたファイルを指定。

```
$ command/stat lazyk_code/prime_numbers.lazy
Max Depth     :         41
  Abst. Depth :          0
  App. Depth  :         41
Count:
  Abst.       :          0
  Index var.  :          0
  I           :         82
  K           :        217
  S           :        240
  iota        :          0
  Jot         :          0
    0         :          0
    1         :          0
  Free Variables:
```

コマンドライン引数で、ラムダ式を直接指定。

```
$ ./command/stat.exe -e:'\ _1'
Max Depth     :          1
  Abst. Depth :          1
  App. Depth  :          0
Count:
  Abst.       :          1
  Index var.  :          1
  I           :          0
  K           :          0
  S           :          0
  iota        :          0
  Jot         :          0
    0         :          0
    1         :          0
  Free Variables:
```

自由変数を含むケース。

```
$ ./command/stat.exe -e:'\ab.bya_4(_3xy)'
Max Depth     :          6
  Abst. Depth :          2
  App. Depth  :          4
Count:
  Abst.       :          2
  Index var.  :          2
  I           :          0
  K           :          0
  S           :          0
  iota        :          0
  Jot         :          0
    0         :          0
    1         :          0
  Free Variables:
    index _1  :          1
    index _2  :          1
    named 'x' :          1
    named 'y' :          2
```
