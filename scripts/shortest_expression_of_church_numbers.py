#!/usr/bin/env python

from typing import List


slen = {}


def count_ski(exp: str) -> int:
    return (len(exp) + 1) // 2


class Operation:
    """演算
    """
    def __init__(self, operator: str, operands: List[int]):
        """_summary_

        Args:
            operator (str): 'direct', 'succ', 'powNN', 'pow', 'mult', 'plus'
            operands (List[int]): オペランドのリスト。
                'direct', 'succ', 'powNN' : 1個
                'pow', 'mult', 'plus' : 2個
        """
        self.operator = operator
        self.operands = operands
        if self.operator in ['direct', 'succ', 'powNN']:
            assert len(self.operands) == 1
        if self.operator in ['pow', 'mult', 'plus']:
            assert len(self.operands) == 2

    def __eq__(self, other) -> bool:
        if self.operator != other.operator:
            return False
        return self.operands == other.operands

    def length(self) -> int:
        """Unlambda形式でのski関数の個数

        Returns:
            int : Unlambda形式でのski関数の個数
        """
        if self.operator == 'direct':
            return count_ski(self.operands[0])

        assert len(self.operands) > 0
        if self.operator == 'succ':
            return count_ski('`s``s`ksk') + slen[self.operands[0]].min_len
        elif self.operator == 'powNN':
            return count_ski('``sii') + slen[self.operands[0]].min_len

        assert len(self.operands) > 1
        if self.operator == 'pow':
            acc = 0
        elif self.operator == 'mult':
            acc = count_ski('``s`ksk')
        elif self.operator == 'plus':
            acc = count_ski('``si`k`s``s`ksk')
        return (acc
                + slen[self.operands[0]].min_len
                + slen[self.operands[1]].min_len)

    def __str__(self):
        if self.operator == 'direct':
            return f"{self.operands[0]}"
        if self.operator in ['succ', 'powNN']:
            return f"{self.operator} {self.operands[0]}"
        if self.operator in ['pow']:
            return f"pow{self.operands[0]} {self.operands[1]}"
        if self.operator in ['mult', 'plus']:
            return f"{self.operator} {self.operands[0]} {self.operands[1]}"

    def to_unlambda(self):
        if self.operator == 'direct':
            return f"{self.operands[0]}"
        if self.operator in ['succ', 'powNN']:
            if self.operator == 'succ':
                acc = '`s``s`ksk'
            elif self.operator == 'powNN':
                acc = '``sii'
            return '` ' + acc + ' ' + slen[self.operands[0]].to_unlambda()
        if self.operator == 'pow':
            return ('` '
                    + slen[self.operands[0]].to_unlambda() + ' '
                    + slen[self.operands[1]].to_unlambda())
        if self.operator in ['mult', 'plus']:
            if self.operator == 'mult':
                acc = '``s`ksk'
            elif self.operator == 'plus':
                acc = '``si`k`s``s`ksk'
            return ('`` ' + acc
                    + ' ' + slen[self.operands[0]].to_unlambda()
                    + ' ' + slen[self.operands[1]].to_unlambda())


class ValAndHist:
    """最短表現のS,K,Iの個数と、それを実現する演算の組み合わせ

    """
    def __init__(self, operations: List[Operation]):
        self.how_to_compose = operations
        self.min_len = None
        self.min_operations = []

    def update_len(self):
        """最新のslenを参照して、最小表現を更新

        Returns:
            _type_: _description_
        """
        updated = False
        for cur_op in self.how_to_compose:
            cur_len = cur_op.length()
            if self.min_len is None or cur_len < self.min_len:
                self.min_len = cur_len
                self.min_operations = [cur_op]
                updated = True
            elif cur_len == self.min_len:
                if cur_op not in self.min_operations:
                    self.min_operations.append(cur_op)
        return updated

    def __str__(self):
        if self.min_len is not None:
            return (f"min_len: {self.min_len} / ["
                    + ' '.join([f" {op}" for op in self.min_operations])
                    + " ]")
        else:
            return "min_len: None"

    def to_unlambda(self):
        return self.min_operations[0].to_unlambda()


def compose(target: int) -> List[Operation]:
    """Church数を合成する方法を列挙

    Args:
        target (int): 合成方法を調べる値

    Returns:
        List[Operation]: 合成方法の一覧
    """
    acc = []
    if target > 0:
        acc.append(Operation('succ', [target - 1]))
    if target == 4:
        acc.append(Operation('powNN', [2]))
    if target == 27:
        acc.append(Operation('powNN', [3]))
    if target == 256:
        acc.append(Operation('powNN', [4]))
    for ex in [2, 3, 4, 5, 6, 7]:
        for base in range(2, 16):
            if base ** ex == target:
                acc.append(Operation('pow', [ex, base]))
    for t in range(2, target):
        if target % t == 0:
            acc.append(Operation('mult', [t, target // t]))
    for t in range(1, target):
        acc.append(Operation('plus', [t, target - t]))
    return acc


def init_slen():
    # 既に最短表現が分かっているchurch数について、値を設定
    slen[ 0] = ValAndHist([Operation('direct', ['`ki'])])
    slen[ 1] = ValAndHist([Operation('direct', ['i'])])
    slen[ 3] = ValAndHist([Operation('direct', ['``s`k```ss`s`sisk'])])
    slen[16] = ValAndHist([Operation('direct', ['```s`sii``s``s`kski'])])
    slen[256] = ValAndHist([Operation('direct', ['```sii```sii``s``s`kski'])])

    # 最短表現が分からなければ、合成方法を洗い出しておく。
    for target in range(256):
        if target not in slen:
            slen[target] = ValAndHist(compose(target))


def main():
    init_slen()
    updated = True
    while updated:
        updated = False
        for target in range(256 + 1):
            if slen[target].update_len():
                updated = True


def shortest_test_format(n: int):
    return f'doAssert {n:3} == "{slen[n].to_unlambda()}".lk2num'


if __name__ == '__main__':
    main()
    for ix in range(256 + 1):
        # print(ix, slen[ix].to_unlambda())
        print(shortest_test_format(ix))
